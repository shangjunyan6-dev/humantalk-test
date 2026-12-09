# 学习量子态的稳定子结构

###### 摘要

本文研究如何学习任意 $n$ 量子比特量子态 $\left|\psi\right\rangle$ 的结构化稳定子分解。对于任意 $\varepsilon>0$，我们要求输出的态 $\left|\phi\right\rangle$ 具有简洁的描述，其稳定子秩为 $\mathsf{poly}(1/\varepsilon)$，并满足 $\left|\psi\right\rangle=\left|\phi\right\rangle+\left|\phi^{\prime}\right\rangle$，其中 $\left|\phi^{\prime}\right\rangle$ 的稳定子保真度至多为 $\varepsilon$。我们首先利用近期建立的量子态 Gowers-$3$ 范数逆定理 [11, STOC’25]，证明了这种分解的存在性。

要学习这种分解，关键在于将该逆定理算法化。为此，我们提出了针对态类 $\mathcal{C}$ 中的态 $\left|\psi\right\rangle$ 的自校正任务：给定 $\left|\psi\right\rangle$ 的一个副本，若它与 $\mathcal{C}$ 中某个态的保真度 $\geq\uptau$，则输出 $\left|\phi\right\rangle\in{\cal C}$，并满足 $|\langle\phi|\psi\rangle|^{2}\geq\Omega(\uptau^{C})$，其中 $C>1$ 是某个常数。在假设高倍增情形下的 Frieman-Rusza（APFR）猜想成立的前提下，我们给出了稳定子态自校正的 $\mathsf{poly}(n,1/\varepsilon)$ 时间算法。该猜想的组合版本已在近期的一项突破性工作 [47, Annals of Math.’25] 中得到解决。

在获得制备 $\left|\psi\right\rangle$ 的酉算子 $U_{\psi}$ 及其受控版本 $\textsf{con}U_{\psi}$ 的访问权限后，我们给出了一个 $\mathsf{poly}(n,1/\varepsilon)$ 时间的协议，用于学习 $\left|\psi\right\rangle$ 的结构化稳定子分解。若不假设 APFR 猜想成立，我们仍能为同一任务提供 $\mathsf{poly}(n,(1/\varepsilon)^{\log 1/\varepsilon})$ 时间的协议。此外，我们还为高稳定子维数的态设计了新的容忍测试器，使该技术能够扩展到寻找这类态的结构化分解。

作为主要应用，我们考虑已知 $U_{\psi}$ 和 $\textsf{con}U_{\psi}$，且 $\left|\psi\right\rangle$ 满足稳定子延展量 $\xi$ 的情况，并为此设计了学习算法。该协议可在 $\mathsf{poly}(n,\xi^{\log\xi})$ 时间内输出一个与 $\left|\psi\right\rangle$ 的距离为常数的态 $\left|\phi\right\rangle$；若假设 APFR 成立，则时间可缩减至 $\mathsf{poly}(n,\xi)$。由此，我们得到了稳定子秩为 $\kappa$ 的态的无条件学习算法，其运行时间为 $\mathsf{poly}(n,\kappa^{\kappa^{2}})$。据我们所知，此前甚至尚未证明能够高效学习稳定子秩为 $\kappa\geq 2$ 的任意态。

## 第 I 部分 引言

### 1 引言

在过去的几十年里，函数的 Gowers 范数在理解经典函数的结构以及整数序列中的模式方面发挥了核心作用 [49, 77, 85, 44, 48, 79, 58]。关于 Gowers 范数的重要研究从定性上表明：如果一个函数 $f$ 的 Gowers 范数较大，它就具有“结构”；如果该范数较小，它就具有“伪随机性”。这种结构与随机性的范式（其内涵超出了 Gowers 范数本身的定义）为数学和理论计算机科学带来了诸多重要成果 [86, 34, 29, 80, 75, 6, 5, 19]。沿着这一思路，Gowers、Green 和 Wolf 的开创性工作 [50, 45] 展示了如何通过将任意具有高 Gowers-$3$ 范数的函数 $f$ 分解为若干结构化对象的和来“提取结构”。随后，Tulsiani 和 Wolf [88] 将这一过程算法化。本文则考虑量子态中类似的“结构与随机性”范式。

近期，[11] 引入了量子态 $\left|\psi\right\rangle$ 的 Gowers-$3$ 范数概念，并表明该范数与量子态的稳定子保真度密切相关。具体而言，它与 $\left|\psi\right\rangle$ 与稳定子态集合 $\mathsf{Stab}$ 中某个态的最大保真度 ${\cal F}_{\mathcal{S}}(\left|\psi\right\rangle)$ 相关。此外，他们还证明了一个逆定理：如果 $\left|\psi\right\rangle$ 的 Gowers-$3$ 范数 $\geq\tau$，则存在某个常数 $C>1$，使得 ${\cal F}_{\mathcal{S}}(\left|\psi\right\rangle)\geq\tau^{C}$ [71, 15]。态的 Gowers 逆定理 [11] 暗示，具有高 Gowers-$3$ 范数的态可能具有“某种结构”，但要高效地获取这种结构，目前仍不清楚。基于这一问题，本文提出了第一个任务：稳定子态自校正。我们受到经典文献 [88, 21] 的启发，将该任务命名为“自校正”。虽然“自校正”一词也已用于量子存储器研究 [12, 23]，但我们尚不清楚这两个领域的自校正是否具有关联。据我们所知，量子计算领域尚未探索这一任务。

具体而言，如果已知 $\left|\psi\right\rangle$ 满足 ${\cal F}_{\mathcal{S}}(\left|\psi\right\rangle)\geq\tau$，该任务要求输出一个稳定子态 $\left|s\right\rangle$，满足 $|\langle s|\psi\rangle|^{2}\geq\tau^{C}$。

自校正可以看作是不可知学习的一种弱化形式。不可知学习的目标是输出一个态 $\left|\phi\right\rangle$，使得对于任意 $\varepsilon>0$，都有 $|\langle\phi|\psi\rangle|\geq\tau-\varepsilon$。近期研究 [54, 30] 探讨了稳定子的不可知学习，并给出了准多项式时间算法。然而，在很多情况下，并不需要将输出态与目标态的距离缩小到 $(\tau-\varepsilon)$，只要达到 $\mathsf{poly}(\tau)$ 级别的接近就足够了；自校正正是满足这一条件的。这一观察促使我们提出了上述问题。

除了与不可知学习的相似之处，一个自然的后续问题是：能否提取出更多的结构？类似于经典研究 [50, 45]，能否将 $\left|\psi\right\rangle$ 写成若干“结构化对象”之和，而这些对象正是稳定子态？在量子计算中，用稳定子态之和来表示量子态 $\left|\psi\right\rangle$ 的方法称为稳定子秩分解。这种分解在理解量子电路和量子态的可模拟性边界方面发挥了重要作用 [25, 22]。事实上，量子计算中最快的几种经典模拟方法之一，就建立在稳定子秩分解的基础之上。由此，一个自然的问题随之而来：能否高效地将任意一个 $\left|\psi\right\rangle$ 分解为结构化部分和非结构化部分？

这一问题可能带来几个应用。首先，可以判断一个未知的 $\left|\psi\right\rangle$ 是否具有简洁的描述；其次，可以利用其结构化部分来学习 $\left|\psi\right\rangle$ 的性质；最后，可以用来学习低稳定子秩的量子态。最后一个应用是量子学习理论中长期未解决的问题。

#### 1.1 主要结果

本文对上述两个问题均给出了肯定回答。在算法多项式Freiman-Ruzha（PFR）猜想成立的假设下，我们给出了一个在多项式时间内完成稳定子自校正的算法；在同一假设下，我们还给出了一个在多项式时间内学习结构化稳定子秩分解的算法。此外，我们还提供了一个不依赖该假设的准多项式时间算法。在详细介绍这些结果之前，我们先讨论加性组合中的相关猜想。

多项式Freiman-Ruzha猜想以Freiman-Ruzha定理[39, 78]为基础。该定理是加性组合的基石，并在理论计算机科学中有多样化的应用[68]。为了表述这一猜想，我们先定义集合的倍增常数：若 $|A+A|\leq K|A|$，其中 $A+A=\{a+a^{\prime}\;;\;a,a^{\prime}\in A\}$，则称集合 $A$ 的倍增常数 $K$。在这一设定下，PFR猜想指出，若 $A\subseteq\mathbb{F}_{2}^{n}$ 满足 $|A+A|\leq K|A|$，则存在一个大小为 $|V|\leq|A|$ 的子空间 $V\subset\mathbb{F}_{2}^{n}$，使得 $A$ 可以由该子空间中至多 $\mathsf{poly}(K)$ 个平移覆盖。这一猜想悬而未决数十年，直到最近，Gowers、Green、Manners和Tao的奠基性工作[47]才将其解决。他们证明了以下组合PFR定理。

###### 定理1.1（组合PFR定理）。

假设 $A\subseteq\mathbb{F}_{2}^{n}$ 的倍增常数 $K$ 满足 $|A+A|\leq K|A|$，那么存在一个大小为 $|H|\leq|A|$ 的子群 $H\subset\textsf{span}(A)$，使得 $A$ 可以由至多 $2K^{9}$ 个 $H$ 的陪集覆盖。

一个自然的问题是，能否将这一结果算法化，即能否找到这样一个子空间 $V$，或者构造一个能够输出 $V$ 的预言机？目前，这一问题尚未得到太多关注，部分原因是 PFR 猜想本身直到最近才得到解决。我们的结果依赖于将上述组合定理算法化的可能性。

###### 猜想1.2（高倍增算法PFR猜想）。

设 $K\geq 1$，并假设 $A\subseteq\mathbb{F}_{2}^{2n}$ 的倍增常数 $K$ 满足 $|A+A|\leq K|A|$。给定 $A$ 的一个随机样本，以及一个能够判断某个元素是否属于 $A$ 的成员资格预言机，是否存在一个运行时间为 $\mathsf{poly}(n,K)$ 的过程，能够输出一个大小至多为 $|A|$ 的子群 $H$ 的成员资格预言机，并使 $A$ 能由 $H$ 的 $\mathsf{poly}(K)$ 个陪集覆盖？

最近，[10]为这一任务提供了一个运行时间为 $\mathsf{poly}(n,2^{K})$ 的算法。在加性组合中，通常假设 $K$ 是常数，或至多为 $n$ 的多对数，此时该算法是高效的，也解决了上述猜想中的小倍增情形。然而，在量子学习中，我们关注的是 $K=\mathsf{poly}(n)$ 的高倍增情形，而这一情形下的猜想仍未解决。我们相信，高倍增情形也将为理解加性组合中的高倍增集合提供新的结构性思路。关于这一问题的进一步讨论见开放问题一节。

###### 本文结果

下面介绍本文的主要结果，并简要说明其意义和背景，随后给出证明概要。

第一个结果是为上文定义的自校正任务提供了一个多项式时间算法。在全文中，我们用 ${\cal F}_{\cal S}\left({\left|\psi\right\rangle}\right)$ 表示 $n$ 量子比特量子态 $\left|\psi\right\rangle$ 的稳定子保真度，即该态与所有稳定子态的最大保真度：

$$
{\cal F}_{\cal S}\left({\left|\psi\right\rangle}\right)=\max_{\left|\phi\right\rangle\in\textsf{Stab}}\{|\langle\phi|\psi\rangle|^{2}},
$$

其中，$\textsf{Stab}$ 表示 $n$ 量子比特的稳定子态集合。

###### 定理1.3（自校正）。

设 $\uptau>0$，$\left|\psi\right\rangle$ 是一个未知的 $n$ 量子比特量子态，且满足 ${\cal F}_{\cal S}\left({\left|\psi\right\rangle}\right)\geq\uptau$。假设高倍增算法PFR猜想（猜想1.2）成立，则存在一个协议，能够使用 $\left|\psi\right\rangle$ 的副本，在 $\mathsf{poly}(n,1/\uptau,\log(1/\delta))$ 时间内，以 $1-\delta$ 的概率输出一个稳定子态 $\left|\phi\right\rangle\in\mathsf{Stab}$，满足 $|\langle\phi|\psi\rangle|^{2}\geq\tau^{C}$，其中 $C>1$ 是一个通用常数。

我们在第4节中给出这一结果的正式陈述。下表将本文结果与该领域最先进的研究成果进行了比较。

| ${\cal F}_{\cal S}(\left\|\psi\right\rangle)=\textsf{opt}$ | 输出 | 访问模型 | 时间复杂度 |
| --- | --- | --- | --- |
| [54] $\textsf{opt}\geq\tau$ | 保真度 $\geq\tau-\varepsilon$ 的稳定子态 | 样本访问 | $2^{n/\tau^{4}}/\varepsilon^{2}$ |
| [30] $\textsf{opt}\geq\tau$ | 保真度 $\geq\tau-\varepsilon$ 的稳定子态 | 样本访问 | $\mathsf{poly}(n,1/\varepsilon)\cdot(1/\tau)^{\log(1/\tau)}$ |
| 本文^(∗) $\textsf{opt}\geq\tau$ | 保真度 $\geq\tau^{C}$ 的稳定子态 | 样本访问 | $\mathsf{poly}(n,1/\tau)$ |

表1汇总了相关结果。在访问模型中，“样本访问”指算法仅能使用 $\left|\psi\right\rangle$ 的副本；“$U_{\psi},\textsf{con}U_{\psi}$ 访问”则指算法可以获得态制备酉算子 $U_{\psi}$ 及其受控版本 $\textsf{con}U_{\psi}$，其中 $U_{\psi}\left|0^{n}\right\rangle=\left|\psi\right\rangle$。表中的^(∗)表示该结果依赖高倍增算法PFR猜想。

如引言所述，对于更困难的不可知学习任务[54, 30]，我们已经给出了准多项式时间算法。相比之下，本文解决的是一个较弱的问题，但我们能够为该问题提供多项式时间算法，前提是高倍增算法PFR猜想成立。此外，该算法仅需要对未知量子态进行单副本和双副本测量。

第二个主要结果涉及结构化分解。为证明上述自校正结果，我们将 [11] 给出的量子态 Gowers-$3$ 范数逆定理算法化。在加性组合和高阶傅里叶分析中，逆定理往往可以导出分解定理[50, 45, 42, 43]。这些定理旨在将有界函数 $f:\mathbb{F}_{2}^{n}\rightarrow\mathbb{C}$ 表示为：

$$
f=\sum_{i=1}^{k}\beta_{i}g_{i}+f_{\text{unstruct}}
$$

其中，对于所有 $i\in[k]$，函数 $g_{i}$ 均属于预先定义的函数类 ${\cal F}$，且能够简洁地表示；$\beta_{i}\in\mathbb{C}$；非结构化部分 $f_{\text{unstruct}}$ 则与 ${\cal F}$ 中的所有函数近似正交，即对于所有 $g\in{\cal F}$，均有 $\langle f,g\rangle\leq\varepsilon$，其中 $\varepsilon>0$ 是一个误差参数。

奠基性的 Goldreich-Levin 算法[41]以奇偶校验函数集合为 ${\cal F}$，能够在 $\mathsf{poly}(n)$ 时间内输出 $f$ 的所有大傅里叶特征，并给出 $f_{\text{unstruct}}$，后者与任何奇偶校验函数的相关性都很低。在二次傅里叶分析中，则可以利用布尔函数的 Gowers-$3$ 范数逆定理[79, 48]，将 $f$ 分解为结构化部分和非结构化部分。其中，结构化部分由二次相位多项式表示；非结构化部分则包含一个 $\ell_{1}$ 范数较低的函数，以及另一个与任何二次函数的相关性都很低的函数。

从算法角度看，Tulsiani 和 Wolf [88] 最初将这些证明转化为算法，而 Briet 和 Castro-Silva [26] 最近进一步改进了这些算法，为该任务提供了经典算法。令人意外的是，他们采用的是去量子化的稳定子自举方法[30]！

受这些结果启发，一个自然的问题是：能否利用量子态 Gowers-$3$ 范数逆定理，得到量子态的结构化稳定子分解定理，并为该定理提供高效算法？我们的第二个主要结果给出了肯定回答。它证明，对于任意运行时间为 $T$ 的稳定子态自校正器，都可以通过迭代应用于任意量子态 $\left|\psi\right\rangle$，从而在 $\mathsf{poly}(n,T)$ 时间内“找到”$\left|\psi\right\rangle$ 的结构化部分和非结构化部分的分解。执行这一递归过程需要访问未知量子态 $\left|\psi\right\rangle$ 的态制备酉算子。全文中，对于 $n$ 量子比特量子态 $\left|\psi\right\rangle$，我们令 $U_{\psi}$ 表示制备该态的酉算子，$\textsf{con}U_{\psi}$ 表示其受控版本。下面正式陈述这一结果。

###### 结果1.4

设算法 ${\cal A}$ 满足以下条件：对于每个 $\varepsilon$，给定一个未知 $n$ 量子比特态 $|\varphi\rangle$ 的副本，只要该态满足 ${\cal F}_{\cal S}(|\varphi\rangle) \geq \varepsilon$，算法就输出一个稳定子态 $|\phi\rangle$，使其与 $|\varphi\rangle$ 的保真度满足 $|\langle\phi|\varphi\rangle|^{2} \geq \eta(\varepsilon)$。那么，存在算法 ${\cal A}^{\prime}$，能够通过访问 $U_{\psi}$ 和 $\textsf{con}U_{\psi}$，在给定任意态 $|\psi\rangle$ 后，调用 ${\cal A}$ 共 $k \leq O(1/\eta(\varepsilon)^{2})$ 次，输出 $\beta \in {\cal B}_{\infty}^{k}$、$\alpha \in {\cal B}_{\infty}$ 以及一组稳定子态 $\{|\phi_{i}\rangle\}_{i\in[k]}$。其中，${\cal B}_{\infty}^{k}$ 是单位球，即 ${\cal B}_{\infty}^{k}=\{a\in\mathbb{C}^{k}:|a_{i}|\leq 1\text{ for all }i\in[k]\}$。这组输出使得 $|\psi\rangle$ 可以写为 $|\psi\rangle=\sum_{i\in[k]}\beta_{i}|\phi_{i}\rangle+\alpha|\phi^{\perp}\rangle$，其中残余态 $|\phi^{\perp}\rangle$ 满足 $|\alpha|^{2}\cdot{\cal F}_{\cal S}(|\phi^{\perp}\rangle)<\varepsilon$。

上述结果可以看作是加性组合中二次傅里叶分析在量子领域的对应。它隐含了两个结论：每个保真度不可忽略的量子态都存在稳定子分解，并且存在算法能够输出这样的分解结构。该结果适用于任意作为基础子程序 ${\cal A}$ 的算法，例如定理1.3中的自校正算法，或 Chen 等人 [30] 的算法。下面以非正式形式给出该结果的一个推论，第6节将给出正式陈述。

###### 推论1.5

对于一个未知 $n$ 量子比特态 $|\psi\rangle$，通过访问 $U_{\psi}$ 和 $\textsf{con}U_{\psi}$，可以采用以下两种算法之一：

- 使用自校正方法，算法的复杂度为 $\mathsf{poly}(n,\varepsilon)$（假设 APFR 猜想1.2 成立）；
- 使用稳定子自举方法，算法的复杂度为 $\mathsf{poly}(n,(1/\varepsilon)^{\log 1/\varepsilon})$。

这些算法会输出 $\beta \in {\cal B}_{\infty}^{k}$、$\alpha \in {\cal B}_{\infty}$ 以及一组稳定子态 $\{|\phi_{i}\rangle\}_{i\in[k]}$，使得 $|\psi\rangle$ 可以写为 $|\psi\rangle=\sum_{i\in[k]}\beta_{i}|\phi_{i}\rangle+\alpha|\phi^{\perp}\rangle$。其中，$k \leq \mathsf{poly}(1/\varepsilon)$，残余态 $|\phi^{\perp}\rangle$ 满足 $|\alpha|^{2}\cdot{\cal F}_{\cal S}(|\phi^{\perp}\rangle) \leq \varepsilon$。

###### 3. 学习低稳定子延展量态

Bravyi 等人 [22] 引入了稳定子延展量这一概念，用于从操作层面量化量子态的“非稳定子性”。具体而言，对于量子态 $|\psi\rangle$，考虑所有可能的稳定子分解 $|\psi\rangle=\sum_{i}c_{i}|\phi_{i}\rangle$（其中 $|\phi_{i}\rangle$ 为稳定子态），其稳定子延展量定义为这些分解中 $\sum_{i}|c_{i}|$ 的最小值。

已有结果表明，可以模拟这些量子态，且模拟运行时间随 $|\psi\rangle$ 的稳定子延展量呈多项式增长。既然低稳定子延展量态可以被高效模拟，那么它们是否也能被高效学习？这是下文讨论的一系列工作 [1, 72, 9, 51, 66, 57, 67] 所关注的主要问题。我们的主要应用为稳定子延展量有界的量子态提供了学习算法，从而肯定了这一可能性。

###### 结果1.6

对于一个未知量子态 $|\psi\rangle$，其稳定子延展量为 $\xi$，并给定对 $U_{\psi}$ 和 $\textsf{con}U_{\psi}$ 的访问，存在以下两种算法：

- 使用自校正方法，算法的复杂度为 $\mathsf{poly}(n,\xi)$（假设 APFR 猜想1.2 成立）；
- 使用稳定子自举方法，算法的复杂度为 $\mathsf{poly}(n,\xi^{\log\xi})$。

这些算法会输出一个量子态 $|\phi\rangle$，它与 $|\psi\rangle$ 的迹距离至多为一个常数。

我们在第7.2节给出这一结果的正式陈述。在此之前，即使给定对 $U_{\psi}$ 和 $\textsf{con}U_{\psi}$ 的访问，我们也不知道任何准多项式时间的算法能够学习这些态。假设 APFR 猜想1.2 成立，我们就解决了 Grewal 等人 [52] 提出的主要开放问题。

# 学习量子态的稳定子结构

###### 摘要

我们考虑学习任意$n$量子比特量子态$\left|\psi\right\rangle$的结构化稳定子分解这一任务。对每个$\varepsilon>0$，输出具有简洁描述、稳定子秩为$\mathsf{poly}(1/\varepsilon)$的态$\left|\phi\right\rangle$，使得$\left|\psi\right\rangle=\left|\phi\right\rangle+\left|\phi^{\prime}\right\rangle$，其中$\left|\phi^{\prime}\right\rangle$的稳定子保真度至多为$\varepsilon$。我们首先利用最近建立的量子态Gowers-$3$范数逆定理[11, STOC’25]证明这种分解存在。

将逆定理算法化是学习这种分解的关键。为此，我们提出相对于态类$\mathcal{C}$的态$\left|\psi\right\rangle$自校正任务。给定$\left|\psi\right\rangle$的副本，它与${\cal C}$中某个态的保真度为$\geq\uptau$，输出$\left|\phi\right\rangle\in{\cal C}$，使其保真度为$|\langle\phi|\psi\rangle|^{2}\geq\Omega(\uptau^{C})$，其中$C>1$为某个常数。在高倍增情形下的算法多项式Frieman-Rusza（APFR）猜想成立的假设下（其组合版本已在近期突破性工作[47, Annals of Math.’25]中解决），我们给出稳定子态自校正的$\mathsf{poly}(n,1/\varepsilon)$时间算法。

给定对制备$\left|\psi\right\rangle$的态制备酉算子$U_{\psi}$及其受控版本$\textsf{con}U_{\psi}$的访问，我们给出一个$\mathsf{poly}(n,1/\varepsilon)$时间协议，学习$\left|\psi\right\rangle$的结构化稳定子分解。不假设APFR时，我们针对同一任务给出$\mathsf{poly}(n,(1/\varepsilon)^{\log 1/\varepsilon})$时间协议。通过为高稳定子维数态给出新的容忍测试器，我们的技术还能扩展到寻找这类态上的结构化分解。

作为主要应用，给定对$U_{\psi}$和$\textsf{con}U_{\psi}$的访问，我们针对保证具有稳定子延展量 $\xi$的态$\left|\psi\right\rangle$给出学习算法。我们给出的协议在$\mathsf{poly}(n,\xi^{\log\xi})$时间内输出与$\left|\psi\right\rangle$相距常数的$\left|\phi\right\rangle$，假设APFR成立时可改进为$\mathsf{poly}(n,\xi)$。这给出了稳定子秩为$\kappa$的态的无条件学习算法，其时间为$\mathsf{poly}(n,\kappa^{\kappa^{2}})$。据我们所知，此前甚至不知道如何高效学习稳定子秩为$\kappa\geq 2$的任意态。

## 第I部分 引言

### 1 引言

过去几十年中，函数的Gowers范数在理解经典函数结构和整数序列中的模式方面发挥了核心作用[49, 77, 85, 44, 48, 79, 58]。有关Gowers范数的重要工作定性地表明，如果函数$f$的Gowers范数大，那么$f$就具有“结构”，如果该范数小，那么$f$就具有“伪随机性”。这种结构与随机性范式（超出Gowers范数本身）帮助数学和理论计算机科学获得了诸多重要结果[86, 34, 29, 80, 75, 6, 5, 19]。沿着这一方向，Gowers、Green和Wolf的奠基性工作[50, 45]展示了如何将任意具有高Gowers-$3$范数的$f$分解成结构化对象之和来“提取结构”，随后Tulsiani和Wolf[88]将其算法化。这里，我们考虑量子态的类似“结构与随机性”范式。

在近期工作中，[11]考虑了量子态$\left|\psi\right\rangle$的Gowers-$3$范数概念，并表明$(i)$它与熟知的稳定子保真度密切相关，即$\left|\psi\right\rangle$与稳定子态$\mathsf{Stab}$之间的最大保真度，记为${\cal F}_{\mathcal{S}}(\left|\psi\right\rangle)$。此外，$(ii)$他们证明了一个逆定理，即如果$\left|\psi\right\rangle$的Gowers-$3$范数为$\geq\tau$，那么对某个$C>1$，有${\cal F}_{\mathcal{S}}(\left|\psi\right\rangle)\geq\tau^{C}$[71, 15]。尽管态的Gowers逆定理[11]暗示具有高Gowers-$3$范数的态可能具有“某种结构”，能否高效获得这种结构仍远不明确。这引出了本文提出的第一个任务，我们称之为稳定子态的自校正^(1)^(1) 1 受经典文献[88, 21]启发，我们选择自校正作为这个任务的名称。虽然自校正已用于量子存储器语境[12, 23]，我们不知道二者是否相关。（据我们所知，量子计算中尚未探索这个任务）。

如果保证$\left|\psi\right\rangle$满足${\cal F}_{\mathcal{S}}(\left|\psi\right\rangle)\geq\tau$，输出满足$|\langle s|\psi\rangle|^{2}\geq\tau^{C}$的稳定子$\left|s\right\rangle$。

可以将自校正视为不可知学习的弱化形式，后者的目标是输出$\left|\phi\right\rangle$，使得对于$\varepsilon>0$有$|\langle\phi|\psi\rangle|\geq\tau-\varepsilon$。近期工作[54, 30]研究了稳定子的不可知学习，并给出了准多项式时间算法。然而，往往无须达到$(\tau-\varepsilon)$接近，只需达到$\mathsf{poly}(\tau)$接近（自校正即足够），这激发了我们的问题。

除了与不可知学习的相似性，一个自然的后续问题是能否提取更多结构，即类似经典工作[50, 45]，能否将$\left|\psi\right\rangle$写成“结构化对象”之和，在这里这些对象就是稳定子态？在量子计算中，将量子态$\left|\psi\right\rangle$表示为稳定子态之和称为稳定子秩分解，它在理解电路和态的可模拟性界限方面发挥了重要作用[25, 22]。事实上，量子计算最快的经典模拟方法之一就基于稳定子秩分解。这自然引出下面的问题。

能否高效地将每个$\left|\psi\right\rangle$分解为结构化部分和非结构化部分？

可以设想这有几个应用。$(i)$了解未知的$\left|\psi\right\rangle$是否具有简洁描述，$(ii)$利用结构化部分学习$\left|\psi\right\rangle$的性质，以及$(iii)$学习低稳定子秩态。最后一个应用是量子学习理论中长期未解的问题。

#### 1.1 主要结果

我们对上述两个问题给出肯定回答。$(i)$在算法多项式Freiman-Ruzsa $(\textsf{PFR})$猜想成立的假设下，给出稳定子的多项式时间自校正算法，以及$(ii)$学习结构化稳定子秩分解的多项式时间算法（假设算法PFR猜想成立），并给出不需要这一假设的准多项式时间算法。在详细介绍这些结果之前，我们讨论加性组合中的猜想。

多项式Freiman-Ruzsa猜想。Freiman-Ruzsa定理[39, 78]是加性组合的基石，在理论计算机科学中具有各种应用[68]。为了陈述猜想，如果$|A+A|\leq K|A|$，其中$A+A=\{a+a^{\prime}\;;\;a,a^{\prime}\in A\}$，我们称集合$A$具有倍增常数$K$。在这一设定下，PFR猜想说，满足$|A+A|\leq K|A|$的集合$A\subseteq\mathbb{F}_{2}^{n}$可由大小为$|V|\leq|A|$的子空间$V\subset\mathbb{F}_{2}^{n}$的$\mathsf{poly}(K)$个平移覆盖。这一猜想悬而未决数十年，最近才被Gowers、Green、Manners和Tao的奠基性工作[47]解决，他们证明了以下结果。

###### 定理1.1。

（组合PFR定理）假设$A\subseteq\mathbb{F}_{2}^{n}$具有倍增常数$K$，那么$A$可由大小为$|H|\leq|A|$的某个子群$H\subset\textsf{span}(A)$的至多$2K^{9}$个陪集覆盖。

自然的问题是能否将其算法化，即能否找到子空间$V$或输出$V$的预言机？这尚未受到太多关注（部分原因是PFR本身直到最近都仍未解决）。我们的结果依赖于这一组合定理可以被算法化。

###### 猜想1.2。

（高倍增算法PFR猜想）令$K\geq 1$。假设$A\subseteq\mathbb{F}_{2}^{2n}$具有倍增常数$K$。给定来自$A$的随机样本和$A$的成员资格预言机（即输入$x$时输出是否$x\in A$），存在一个$\mathsf{poly}(n,K)$时间过程，输出子群$H$的成员资格预言机（其大小至多为$|A|$），使得$A$被$H$的$\mathsf{poly}(K)$个陪集覆盖。

最近，[10]针对这一任务给出了$\mathsf{poly}(n,2^{K})$时间算法。在加性组合中，通常假设$K$为常数（或至多为$n$的多对数），这时该结果是高效的，并解决了上述猜想的小倍增情形。在量子学习中，我们关注$K=\mathsf{poly}(n)$的高倍增情形，此时该猜想仍未解决。我们相信，这一情形也会激发从结构上理解加性组合中这些高倍增集合的新思路。进一步讨论见开放问题一节。

###### 我们的结果。

现在可以陈述我们的结果了。在此过程中，我们会简要讨论其意义和背景，随后给出证明概要。

1. 自校正。第一个结果是一个解决上文定义的自校正任务的多项式时间算法。全文中，我们将态$\left|\psi\right\rangle$的稳定子保真度定义为它与所有稳定子态的最大保真度，即

$$
{\cal F}_{\cal S}\left({\left|\psi\right\rangle}\right)=\max_{\left|\phi\right\rangle\in\textsf{Stab}}\{|\langle\phi|\psi\rangle|^{2}\},
$$

其中Stab是$n$量子比特稳定子态的类。

###### 定理1.3。

（自校正）令$\uptau>0$。令$\left|\psi\right\rangle$为满足${\cal F}_{\cal S}\left({\left|\psi\right\rangle}\right)\geq\uptau$的未知$n$量子比特量子态。假设高倍增算法PFR猜想1.2成立，则存在一个协议，使用$\mathsf{poly}(n,1/\uptau,\log(1/\delta))$时间和$\left|\psi\right\rangle$的副本，以$1-\delta$的概率输出满足$|\langle\phi|\psi\rangle|^{2}\geq\tau^{C}$的$\left|\phi\right\rangle\in\mathsf{Stab}$（其中$C>1$为通用常数）。

我们在第4节给出这一结果的正式陈述。下表将我们的工作与这一方向上最先进的结果进行比较。

| ${\cal F}_{\cal S}(\left\|\psi\right\rangle)=\textsf{opt}$ | 输出 | 访问模型 | 时间复杂度 |
| --- | --- | --- | --- |
| [54] $\textsf{opt}\geq\tau$ | 保真度为$\geq\tau-\varepsilon$的稳定子态 | 样本访问 | $2^{n/\tau^{4}}/\varepsilon^{2}$ |
| [30] $\textsf{opt}\geq\tau$ | 保真度为$\geq\tau-\varepsilon$的稳定子态 | 样本访问 | $\mathsf{poly}(n,1/\varepsilon)\cdot(1/\tau)^{\log(1/\tau)}$ |
| 本文^(∗) $\textsf{opt}\geq\tau$ | 保真度为$\geq\tau^{C}$的稳定子态 | 样本访问 | $\mathsf{poly}(n,1/\tau)$ |

表1. 结果汇总。在访问模型中，样本访问指仅给定$\left|\psi\right\rangle$副本的算法，$U_{\psi},\textsf{con}U_{\psi}$访问指给定态制备酉算子$U_{\psi}$（及其受控版本$\textsf{con}U_{\psi}$）访问的算法，其中$U_{\psi}\left|0^{n}\right\rangle=\left|\psi\right\rangle$。本文上的^(∗)表示它依赖高倍增算法PFR猜想。

正如引言所述，对于更困难的不可知学习任务[54, 30]，我们已有准多项式算法。相比之下，我们的工作可视为回答一个较弱的问题，不过另一方面，我们能够针对这一任务给出多项式时间算法（假设高倍增算法PFR猜想成立）。此外，我们指出，算法仅涉及对未知量子态的单副本和双副本测量。

2. 结构化分解。为证明自校正结果，我们的主要贡献是将[11]建立的量子态Gowers-$3$逆定理算法化。在加性组合和高阶傅里叶分析中，逆定理往往蕴含分解定理[50, 45, 42, 43]，其目标是将有界函数$f:\mathbb{F}_{2}^{n}\rightarrow\mathbb{C}$表示为

$$
f=\sum_{i=1}^{k}\beta_{i}g_{i}+f_{\text{unstruct}}
$$

其中，对所有$i\in[k]$，$g_{i}$均是定义的函数类${\cal F}$中可简洁表示的函数，$\beta_{i}\in\mathbb{C}$，而$f_{\text{unstruct}}$与${\cal F}$中所有函数近乎正交，即对于所有$g\in{\cal F}$有$\langle f,g\rangle\leq\varepsilon$（其中$\varepsilon>0$为某个误差参数）。值得注意的是，奠基性的Goldreich-Levin算法[41]以奇偶校验函数集合为${\cal F}$，在$\mathsf{poly}(n)$时间内输出$f$的所有大的傅里叶特征，以及与任何奇偶校验函数相关性均低的$f_{\text{unstruct}}$。在二次傅里叶分析中，利用布尔函数Gowers-$3$范数逆定理[79, 48]可获得$f$以二次相位多项式表示的结构化分解，以及一个非结构化部分，其中包括一个$\ell_{1}$范数低的函数和另一个与任何二次函数相关性均低的函数。从算法角度看，Tulsiani和Wolf[88]最初将这些证明算法化，最近Briet和Castro-Silva[26]进行了改进，给出这一任务的经典算法，令人意外的是，其途径是去量子化的稳定子自举[30]！

受这些结果启发，量子设定下的自然问题是，能否利用量子态Gowers-$3$范数逆定理，给出量子态的结构化稳定子分解定理，而且它是否具有高效算法？我们的第二个主要结果给出肯定回答，证明任意运行时间为$T$的稳定子态自校正器都能迭代应用于任意态$\left|\psi\right\rangle$，在$\mathsf{poly}(n,T)$时间内“找到”$\left|\psi\right\rangle$的结构化部分与非结构化部分分解。为执行这一递归过程，需要访问未知态$\left|\psi\right\rangle$的态制备酉算子。全文中，对于$n$量子比特量子态$\left|\psi\right\rangle$，令$U_{\psi}$为制备$\left|\psi\right\rangle$的酉算子，$\textsf{con}U_{\psi}$为$U_{\psi}$的受控版本。现在更正式地陈述这一结果。

###### 结果1.4。

设算法${\cal A}$满足，对每个$\varepsilon$，给定满足${\cal F}_{\cal S}\left({\left|\varphi\right\rangle}\right)\geq\varepsilon$的未知$n$量子比特态$\left|\varphi\right\rangle$的副本，输出满足$|\langle\phi|\varphi\rangle|^{2}\geq\eta(\varepsilon)$的稳定子态$\left|\phi\right\rangle$。那么存在一个算法${\cal A}^{\prime}$，使得对每个$\left|\psi\right\rangle$，给定对$U_{\psi},\textsf{con}U_{\psi}$的访问，调用$\mathcal{A}$共$k\leq O(1/\eta(\varepsilon)^{2})$次，并输出$\beta\in{\cal B}_{\infty}^{k},\alpha\in{\cal B}_{\infty}$，^(2)^(2) 2 这里${\cal B}_{\infty}^{k}$指单位球，即${\cal B}_{\infty}^{k}=\{a\in\mathbb{C}^{k}:|a_{i}|\leq 1\text{ for all }i\in[k]\}$。以及稳定子$\{\left|\phi_{i}\right\rangle\}_{i\in[k]}$，使得可将$\left|\psi\right\rangle$写成

$$
\left|\psi\right\rangle=\sum_{i\in[k]}\beta_{i}\left|\phi_{i}\right\rangle+\alpha\left|\phi^{\perp}\right\rangle,
$$

其中残余态$\left|\phi^{\perp}\right\rangle$满足$|\alpha|^{2}\cdot{\cal F}_{\cal S}\left({\left|\phi^{\perp}\right\rangle}\right)<\varepsilon$。

上述结果可视为加性组合中二次傅里叶分析的量子对应。我们强调，这一结果隐含表明，$(i)$每个稳定子保真度不可忽略的量子态均存在稳定子分解，以及$(ii)$给出输出这种结构的算法。上述结果可用于任意基础子程序${\cal A}$，如定理1.3中的自校正算法或Chen等人[30]的算法。下面非正式地给出其推论（第6节将正式陈述）。

###### 推论1.5。

对于未知$n$量子比特态$\left|\psi\right\rangle$，给定对$U_{\psi},\textsf{con}U_{\psi}$的访问，存在一个

1. $\qquad 1.$   

  $\mathsf{poly}(n,\varepsilon)$的使用自校正的算法（假设APFR猜想1.2成立），
2. $\qquad 2.$   

  $\mathsf{poly}(n,(1/\varepsilon)^{\log 1/\varepsilon})$时间的使用稳定子自举的算法，

它输出$\beta\in{\cal B}_{\infty}^{k},\alpha\in{\cal B}_{\infty}$和稳定子态$\{\left|\phi_{i}\right\rangle\}_{i\in[k]}$，使得可将$\left|\psi\right\rangle$写成

$$
\left|\psi\right\rangle=\sum_{i\in[k]}\beta_{i}\left|\phi_{i}\right\rangle+\alpha\left|\phi^{\perp}\right\rangle,
$$

其中$k\leq\mathsf{poly}(1/\varepsilon)$且残余态$\left|\phi^{\perp}\right\rangle$满足$|\alpha|^{2}\cdot{\cal F}_{\cal S}\left({\left|\phi^{\perp}\right\rangle}\right)\leq\varepsilon$。

###### 3. 学习低稳定子延展量态。

Bravyi等人[22]引入稳定子延展量这一概念，作为从操作层面量化量子态“非稳定子性”的方式。总体而言，量子态$\left|\psi\right\rangle$的稳定子延展量定义为在$\left|\psi\right\rangle=\sum_{i}c_{i}\left|\phi_{i}\right\rangle$的所有可能稳定子分解上优化所得的最小$\sum_{i}|c_{i}|$，其中$\left|\phi_{i}\right\rangle$为稳定子态。这些结果给出了$\left|\psi\right\rangle$的模拟算法，运行时间随$\left|\psi\right\rangle$的稳定子延展量呈多项式增长。一个自然的问题是，既然低稳定子延展量态可被高效模拟，它们能否也被高效学习？这是一系列工作（下文讨论）[1, 72, 9, 51, 66, 57, 67]的主要追求。我们的主要应用通过给出有界稳定子延展量态的学习算法，对此作出肯定回答。

###### 结果1.6。

给定对稳定子延展量为$\xi$的未知$\left|\psi\right\rangle$的$U_{\psi},\textsf{con}U_{\psi}$访问，存在一个

1. $\qquad 1.$   

  $\mathsf{poly}(n,\xi)$的使用自校正的算法（假设APFR猜想1.2成立），
2. $\qquad 2.$   

  $\mathsf{poly}(n,\xi^{\log\xi})$的使用稳定子自举的算法，

它输出$\left|\phi\right\rangle$，其与$\left|\psi\right\rangle$的迹距离至多为常数。

我们在第7.2节给出这一结果的正式陈述。此前我们不知道学习这些态的任何准多项式算法（即使给定对$U_{\psi},\textsf{con}U_{\psi}$的访问）。假设APFR猜想1.2成立，我们解决了Grewal等人[52]提出的主要开放问题。

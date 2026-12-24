#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  set document(title:meta.at("title",default:""),author:())
  set page(paper:"a4",margin:(left:76.6pt,right:76.6pt,top:99.2pt,bottom:85.05pt),
    background:context {
      let page-no=counter(page).get().first()
      place(top+left,dx:if calc.odd(page-no) {490.3pt}else{197.8pt},dy:763pt,
        text(font:latin-serif,size:14pt,top-edge:14pt,bottom-edge:0pt,counter(page).display("1")))
    })
  set text(font:zh-fangsong,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:21pt,all:true),leading:7.5pt,spacing:7.5pt,justify:false)
  set heading(numbering:none)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let names=("三、项目立论依据","四、项目研究方案","五、项目研究基础与条件")
  let keys=("rationale","body","foundation")
  let prompts=(
    ([研究意义、国内外研究现状综述、项目创新之处、主要参考文献及出处（注：可自行加],[页）。]),
    ([研究目标、研究内容、拟解决的关键问题、拟采取的研究方法、技术路线、实验方案及],[可行性分析、研究计划及预期进展（注：可自行加页）。]),
    ([已取得的研究成绩以及与项目有关的研究工作积累、已具备的实验条件；尚缺少的实验],[条件和拟解决的途径。]),
  )
  let row(t,indent:0pt)=context {
    let tt=text(font:zh-fangsong,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,t)
    let w=measure(box(tt)).width+1pt
    let maxw=431.3pt - indent
    block(height:18pt,above:0pt,below:0pt,pad(left:indent,scale(x:if w>maxw {maxw / w*100%}else{100%},y:100%,origin:top+left,reflow:true,box(width:w,tt))))
  }
  let content(i)={
    block(above:0pt,below:0pt,sticky:true,{
      row([内容包括：])
      row(prompts.at(i).first(),indent:32pt)
      row(prompts.at(i).last())
    })
    if s(keys.at(i))!=[] {block(above:5pt,below:0pt,s(keys.at(i)))}
    if i==0 and (slots.at("bibliography", default: none) not in (none, [], [ ])) {block(above:7.5pt,render-bib(s("bibliography")))}
  }
  for i in range(3) {
    if i>0 {pagebreak(weak:true)}
    v(8.4pt)
    block(width:100%,height:37.35pt,above:0pt,below:0pt,pad(left:2.85pt,text(font:latin-serif.slice(0,2)+zh-sans,size:16pt,top-edge:16pt,names.at(i))))
    context {
      let h=if i==0 {403.5pt}else{331.2pt}
      let t=content(i)
      let natural=measure(block(width:431.3pt,t)).height+15pt
      block(width:100%,height:if natural>h {auto}else{h},breakable:natural>h,stroke:1.5pt,inset:(x:5.45pt,top:6.25pt,bottom:8.75pt),above:0pt,below:0pt,t)
    }
  }
}

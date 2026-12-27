#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  set document(title:meta.at("title",default:""),author:())
  set page(paper:"a4",margin:(top:72.25pt,bottom:72pt,left:79.9pt,right:83.5pt),
    background:context place(top+left,dy:783pt,block(width:595.28pt,align(center,text(font:latin-sans,size:14pt,top-edge:14pt,bottom-edge:0pt,counter(page).display("1"))))))
  set text(font:zh-fangsong,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh",overhang:false)
  set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show std.heading: set text(size:12pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {set block(above:gap, below:gap);it}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let bold(t)=text(font:zh-fangsong,size:12pt,weight:"bold",stroke:.12pt,t)
  let prompts=(
    ([#bold([1.选题依据])（国内外研究现状及选题价值，限 800 字以内）],),
    ([#bold([2.研究内容])（研究对象，拟解决的关键科学问题，研究目标，与黑龙江省经济建设],[的紧密程度，限 2000 字以内）]),
    ([#bold([3.研究方案])（限 1500 字以内）],),
    ([#bold([4.特色与创新之处])（限 1000 字以内）],),
    ([#bold([5.研究计划及预期结果])（限 500 字以内）],),
    ([#bold([6.研究基础])（与本项目相关的研究工作积累和已取得的研究工作成绩；已具备的科],[研条件，尚缺少的科研条件和拟解决的途径；正在承担的与本项目相关的科研项],[目情况，限 1000 字以内）]),
  )
  let keys=("rationale","body","methods","innovation","outcomes","foundation")
  let heights=(211.6pt,254.2pt,166.3pt,152.3pt,153.3pt,220.1pt)
  let row(t)=context {
    let tt=text(font:zh-fangsong,size:12pt,top-edge:12pt,bottom-edge:0pt,t)
    let w=measure(box(tt)).width+1pt
    block(height:15pt,above:0pt,below:0pt,scale(x:if w>421pt {421pt / w*100%}else{100%},y:100%,origin:top+left,reflow:true,box(width:w,tt)))
  }
  let box-content(i)={
    block(above:0pt,below:0pt,sticky:true,{for t in prompts.at(i){row(t)}})
    if s(keys.at(i))!=[] {block(above:5pt,below:0pt,s(keys.at(i)))}
    if i==0 and (slots.at("bibliography", default: none) not in (none, [], [ ])) {block(above:5pt,render-bib(s("bibliography")))}
  }
  let frame(i)=context {
    let t=box-content(i);let h=heights.at(i)
    let natural=measure(block(width:421pt,t)).height+13pt
    block(width:100%,height:if natural>h {auto}else{h},breakable:natural>h,stroke:.5pt,
      inset:(x:5.45pt,top:6.2pt,bottom:6.8pt),above:0pt,below:0pt,t)
  }
  block(width:100%,height:25pt,above:0pt,below:0pt,align(center,text(font:latin-serif.slice(0,2)+zh-sans,size:16pt,top-edge:16pt)[三、申 报 项 目 信 息]))
  frame(0)
  frame(1)
  pagebreak(weak:true)
  block(width:100%,height:31.2pt,above:0pt,below:0pt,pad(left:10.2pt,top:8pt,[#bold([注：])面上资助人员“项目名称”须与博士后进站课题保持一致。]))
  frame(2)
  frame(3)
  frame(4)
  pagebreak(weak:true)
  frame(5)
}

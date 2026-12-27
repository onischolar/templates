#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let val(k)=meta.at(k,default:"")
  let blind=meta.at("is_blind",default:false)
  let authors=if blind {()}else{meta.at("authors",default:())}
  set document(title:meta.title,author:())
  let footer=context align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1")))
  set page(paper:"a4",margin:(left:82.2pt,right:82.2pt,top:104.9pt,bottom:99.25pt),
    background:context place(top+left,dy:770pt,block(width:595.28pt,footer)))
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  set heading(numbering:none)
  show std.heading: set text(size:12pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let row(t,indent:0pt,bold:false)=context {
    let tt=text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,weight:if bold {"bold"}else{"regular"},t)
    let w=measure(box(tt)).width + 1pt
    let avail=430.8pt - indent
    block(height:33.05pt,above:0pt,below:0pt,pad(left:indent,
      scale(x:if w>avail {avail / w*100%}else{100%},y:100%,origin:top+left,reflow:true,box(width:w,tt))))
  }
  let names=("（一）立项目的和意义","（二）研究内容和拟解决的关键科学问题","（三）拟采取的研究方案与可行性分析","（四）进度安排","（五）考核指标","（六）工作基础和条件","（七）其它")
  let prompts=(
    (([阐述立项必要性，分析项目成果推广应用的前景和可能产生的效益，需列出],26.25pt),([主要参考文献。],0pt)),
    (([详细说明项目的研究内容，并明确要重点解决的主要技术难点和关键科学问],32.05pt),([题。],0pt)),
    (),(),
    (([说明本项目的预期目标、成果及其表现形式、考核指标，考核指标要求明确、],32.05pt),([具体、可检查验收。],0pt)),
    (([阐述已获得的与本项目相关的国家或省部级项目及其成果产出情况，并说明],32.05pt),([项目实施必须的人员条件、资金条件、基础条件和其他相关条件。],0pt)),
    (([与本项目相关的其它内容和证明材料（包括已有的新技术或科研成果相关证],32.05pt),([明）。],0pt)),
  )
  let keys=("rationale","body","methods","schedule","outcomes","foundation","other")
  v(5.4pt)
  block(height:35.5pt,above:0pt,below:0pt,text(font:latin-serif.slice(0,2)+zh-sans,size:16pt,top-edge:16pt)[二、正文（提纲）])
  for i in range(7){
    block(above:0pt,below:0pt,sticky:true,{
      row(names.at(i),indent:6pt,bold:true)
      for (t,ind) in prompts.at(i){row(t,indent:ind)}
    })
    context {let c=s(keys.at(i)); if measure(block(width:430.8pt,c)).height>.1pt {block(breakable:true,above:6pt,below:6pt,c)}}
    if i==0 and (slots.at("bibliography", default: none) not in (none, [], [ ])) {block(above:6pt,below:6pt,render-bib(s("bibliography")))}
  }
  pagebreak(weak:true)
  set page(paper:"a4",flipped:true,margin:(left:99.5pt,right:104.6pt,top:82.2pt,bottom:82.2pt),
    background:context place(top+left,dx:-2.85pt,dy:523.5pt,block(width:841.89pt,footer)))
  v(5.5pt)
  block(height:38.85pt,above:0pt,below:0pt,text(font:latin-serif.slice(0,2)+zh-sans,size:16pt,top-edge:16pt)[三、项目主要参加人员（包括项目负责人）])
  let row-data(i)={
    let a=authors.at(i - 1,default:(:))
    let nm=a.at("name",default:"")
    let org=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(v=>v!="").dedup().join("；")
    let field(k)=if blind or nm=="" {""}else{val("person"+str(i)+"_"+k)}
    (nm,field("gender"),field("age"),field("position"),field("specialty"),org,field("months"),[])
  }
  let rows=range(2,calc.max(9,authors.len()+1)).map(i=>row-data(i)).flatten()
  let roster(blank-height:12.3pt,ypad:6pt)=table(columns:(61.1pt,41.8pt,41.9pt,69.6pt,76.7pt,226.5pt,66.3pt,53.9pt),
    rows:(28.1pt,77.7pt,auto,28pt,..range(calc.max(7,authors.len() - 1)).map(i=>auto)),
    stroke:.5pt,inset:(x:4pt,y:ypad),align:center+horizon,
    table.cell(colspan:8,text(size:15pt,weight:"bold")[项目负责人]),
    [姓  名],[性别],[年龄],[职务/职称],[专  业],[所在单位],
    text(size:10.5pt)[投入本项目#linebreak()的全时工作#linebreak()时间（人#linebreak()月）],text(size:10.5pt)[签名],
    ..row-data(1).map(t=>if t==[] or t=="" {box(height:2.3pt,[])}else{t}),
    table.cell(colspan:8,text(size:15pt,weight:"bold")[主要参加人员]),
    ..rows.map(t=>if t==[] or t=="" {box(height:blank-height,[])}else{t}))
  context {
    let available=595.28pt - 82.2pt - 82.2pt - 5.5pt - 38.85pt - 3pt
    let natural=measure(block(width:637.8pt,roster())).height
    let excess=calc.max(0pt,natural - available)
    let blank-rows=calc.max(0,8 - authors.len())
    let blank=if blank-rows>0 {calc.max(3pt,12.3pt - excess/blank-rows)}else{12.3pt}
    let h2=measure(block(width:637.8pt,roster(blank-height:blank))).height
    let ypad=calc.max(3pt,6pt - calc.max(0pt,h2 - available)/(2*(calc.max(7,authors.len()-1)+1)))
    roster(blank-height:blank,ypad:ypad)
  }
}

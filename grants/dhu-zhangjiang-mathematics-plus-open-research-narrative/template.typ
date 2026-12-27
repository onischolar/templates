#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let val(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(v)=v not in ("",none,[],[ ])
  let blind=val("is_blind")==true
  let members=if blind {()} else {meta.at("authors",default:()).filter(a=>has(a.at("name",default:"")))}
  set document(title:if has(val("project_title")) {val("project_title")} else {val("title")},author:())
  set page(paper:"a4",margin:(left:78.3pt,right:74.8pt,top:69.7pt,bottom:70.9pt))
  set text(font:zh-fangsong,size:11pt,lang:"zh",top-edge:11pt,bottom-edge:0pt,overhang:false)
  set par(leading:5pt,spacing:5pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show std.heading: set text(size:11pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let label(t)={
    pad(left:.65pt,block(above:0pt,below:0pt,sticky:true,text(size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"bold",stroke:.22pt + black,t)))
    v(2.95pt)
  }
  let tcell(c)=table.cell(breakable:false,inset:(top:2.55pt,bottom:10.65pt,left:5.5pt,right:5.5pt),c)
  let thead(c)=table.cell(breakable:false,inset:(top:2.55pt,bottom:7.95pt,left:5.5pt,right:5.5pt),c)
  let input(a,i,k,key)={
    let v=val("member"+str(i)+"_"+k)
    if has(v) {v} else {a.at(key,default:"")}
  }
  let rows=members.enumerate().map(((i,a))=>{
    let nm=a.at("name",default:"")
    let rank=input(a,i+1,"rank","academic_title")
    let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
    let row=(nm,[#units.join("；")#if has(rank) {if units.len()>0 {h(.35em)};rank}],input(a,i+1,"field","research_field"),input(a,i+1,"task","project_task"))
    row.map(tcell)
  }).flatten()
  let roomy(min,c)=context {
    let inner=431.2pt
    let h0=measure(block(width:inner,above:0pt,below:0pt,c)).height
    if h0 < min {
      block(width:inner,height:min,above:0pt,below:0pt,breakable:false,c)
    } else {c}
  }
  let boxrow(min,c)=table.cell(breakable:true,
    inset:(left:5.5pt,right:5.5pt,top:2.55pt,bottom:7.95pt),roomy(min,c))
  let paragraph=(body)=>block(above:0pt,below:5pt,sticky:true,body)
  label([二、团队成员及分工])
  table(columns:(56.6pt,141.8pt,90.7pt,153.1pt),stroke:1.5pt,align:left+top,
    table.header(thead([姓名]),thead([单位及职称]),thead([研究领域]),thead([任务分工])),
    ..(rows+range(calc.max(0,8 - rows.len())).map(_=>tcell(block(height:11pt,above:0pt,below:0pt)))),
  )
  v(1.55pt)
  table(columns:(442.2pt,),stroke:1.5pt,align:left+top,
    table.header(repeat:false,table.cell(stroke:none,breakable:false,inset:(left:.65pt,right:0pt,top:0pt,bottom:7.95pt),
      text(size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"bold",stroke:.22pt + black)[三、研究基础])),
    table.hline(y:1,stroke:1.5pt),
    boxrow(81.7pt,[
      #paragraph([简述两名负责人的相关研究基础及代表性成果，可另附简历。])
      #s("foundation")
      #if not blind {s("foundation-private")}
    ]),
  )
  pagebreak(weak:true)
  label([四、研究计划与预期成果])
  table(columns:(442.2pt,),stroke:1.5pt,align:left+top,
    boxrow(331.2pt,[
      #paragraph([简要说明实际需求、拟解决的数学问题、研究内容与方法、双方合作分工及一年期工作安#linebreak()排。])
      #s("body")
      #if (slots.at("bibliography", default: none) not in (none, [], [ ])) {block(above:5pt,below:5pt,sticky:true)[参考文献];render-bib(s("bibliography"))}
    ]),
    boxrow(132.7pt,[
      #paragraph([预期成果：科学研究、人才培养、技术应用或成果转化等，填写适用内容及具体目标。])
      #s("expected-results")
    ]),
  )
}

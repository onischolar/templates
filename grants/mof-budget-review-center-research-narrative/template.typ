#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:[])
  let has(v)=v!=none and v!="" and v!=[] and v!=[ ]
  let blind=meta.at("is_blind",default:false)
  let author-list=if blind {()} else {meta.at("authors",default:())}
  let val(a,k)=str(a.at(k,default:""))
  let he=zh-sans
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(x:85.1pt,top:76.7pt,bottom:87.7pt),
    header-ascent:29%,header:pad(left:5.7pt,right:-14.2pt,{
      block(width:100%,height:18pt,above:0pt,below:0pt,{
        set text(font:he,size:10pt,top-edge:10pt,bottom-edge:0pt)
        h(53.75pt)
        [财政部预算评审中心课题申报书]
        h(51.4pt)
        [2026版]
      })
      place(top + left,dx:1.5pt,dy:27.75pt,line(length:432.1pt,stroke:.8pt))
    }),
    footer-descent:7.8%,footer:context align(center,text(font:latin-sans,size:12pt,counter(page).display("1"))))
  set text(font:he,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:0pt,leading:10.1pt,spacing:10.1pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let step=text.size+par.leading
    if it.placement==none {block(above:step,below:step,it)}
    else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let label(t)=block(width:100%,height:36.9pt,above:0pt,below:0pt,sticky:true,pad(left:35.7pt,
    text(t,size:15pt,top-edge:15pt)))
  let field(t,v,h0)={
    label(t)
    block(width:100%,above:0pt,below:0pt,stroke:.5pt,breakable:has(v),
      height:if has(v) {auto} else {h0},inset:(left:3pt,right:3pt,top:6.8pt,bottom:6pt),{
        block(width:100%,above:0pt,below:8pt,sticky:has(v),[（可加页）])
        if has(v) {v}
      })
  }
  field([二、研究主要内容],s("body"),630pt)
  pagebreak(weak:true)
  field([三、工作方案（包括时间进度、阶段目标和预期成果等）],s("workplan"),630pt)
  pagebreak(weak:true)
  let method=s("methods")
  let refs=s("bibliography")
  let m=if has(method) or has(refs) {
    if has(method) {method}
    if has(refs) {render-bib(refs)}
  } else {[]}
  field([四、研究方法及本课题的创新之处],m,640.45pt)
  pagebreak(weak:true)
  label([五、承担单位（合作单位）及主要研究人员])
  set par(leading:10.1pt,spacing:10.1pt,justify:false)
  let lead=author-list.at(0,default:(:))
  let others=if author-list.len()>1 {author-list.slice(1)} else {()}
  let unit(a)=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(x=>x!="").join("；")
  let row(a)=(val(a,"name"),val(a,"gender"),val(a,"age"),val(a,"position"),val(a,"specialty"),val(a,"research_time_percent"),val(a,"project_task"),unit(a),[])
  let lead-cols=(41pt,23.4pt,23.4pt,41.4pt,48.9pt,56.3pt,61.5pt,54pt,75.2pt)
  let team-cols=(41pt,26pt,20.8pt,41.4pt,51.7pt,63.3pt,64.8pt,47.6pt,68.5pt)
  table(columns:(94.9pt,1fr),rows:(34.55pt,34.55pt),inset:4pt,align:center+horizon,stroke:.5pt,
    [承担单位],[#(if not blind {meta.at("host_unit",default:"")})],
    [合作单位],[#(if not blind {meta.at("partner_unit",default:"")})])
  table(columns:lead-cols,rows:(34.6pt,64.1pt,if has(lead.at("name",default:"")) {auto} else {62.9pt}),inset:(x:2pt,y:6pt),align:center+horizon,stroke:.5pt,
    table.header(table.cell(colspan:9,[课题负责人]),
      [姓名],[性\ 别],[年\ 龄],[职务\ 职称],[业务专\ 业],[为本课题\ 工作时间\ (%)],[在课题中\ 分担的任务],[所在单位],[身份证件号\ 码]),
    ..row(lead))
  let rest=others.map(row)
  let row-min=if author-list.len()==0 {9} else {6}
  let blank-rows=range(calc.max(0,row-min - rest.len())).map(i=>([],[],[],[],[],[],[],[],[]))
  table(columns:team-cols,rows:(34.5pt,) + rest.map(_=>auto) + blank-rows.map(_=>34.55pt),
    inset:(x:2pt,y:7pt),align:center+horizon,stroke:.5pt,
    table.header(table.cell(colspan:9,[主要研究人员])),
    ..(rest+blank-rows).flatten())
  block(above:3.9pt,below:0pt,pad(left:5.7pt,[注：可加页]))
}

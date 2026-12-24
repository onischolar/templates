#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let names=if named {meta.authors.map(a=>a.name)}else{()}
 let get(k,private:false)={
  let x=meta.at(k,default:none)
  if x==none or (private and not named) {""}else{x}
 }
 let song=(..latin-serif,..zh-serif).dedup()
 let black=zh-sans
 let tx(x,s:12pt,f:song,w:"regular")=text(x,font:f,size:s,top-edge:s,bottom-edge:0pt,weight:w)
 let kai(x,s:18pt)=tx(x,s:s,f:zh-kai,w:"bold")
 let field(k,x)=([#kai(k)],block(width:100%,stroke:(bottom:.65pt),inset:(bottom:4pt),align(center,kai(x))))
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:90pt,right:90pt),header:none,footer:none,numbering:none)
 set text(font:song,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:24pt,all:true),leading:11.4pt,spacing:11.4pt,justify:true)
 {
  set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:false)
  let details(gap:15pt)=pad(left:42pt,right:26pt,grid(columns:(103pt,1fr),row-gutter:gap,
   ..field([题目名称：],meta.title),
   ..field([题目类型：],get("topic_type")),
   ..field([学生姓名：],names.join("、")),
   ..field([专　　业：],get("major",private:true)),
   ..field([学　　院：],get("school",private:true)),
   ..field([年　　级：],get("cohort",private:true)),
   ..field([指导教师：],get("supervisor",private:true))))
  context{
   let excess=calc.max(0pt,measure(details(),width:415pt).height - 245pt)
   v(calc.max(24pt,97pt - excess*.35))
   align(center,kai([北京石油化工学院],s:22pt))
   v(31pt)
   align(center,kai([本科毕业设计（论文）开题报告],s:22pt))
   v(calc.max(20pt,92pt - excess*.35))
   details(gap:calc.max(7pt,15pt - calc.max(0pt,excess - 90pt)/6))
   v(calc.max(12pt,59pt - excess*.30))
   align(center,tx(if get("proposal_date",private:true)!="" {get("proposal_date",private:true)}else{"____ 年　____ 月　____ 日"},s:14pt))
  }
 }
 pagebreak(weak:true)
 counter(page).update(1)
 set page(footer:context align(center,tx(counter(page).display("1"),s:9pt)),footer-descent:13pt)
 set heading(numbering:(..ns)=>{
  let xs=ns.pos()
  if xs.len()==1 {numbering("一、",xs.first())}
  else if xs.len()==2 {numbering("（一）",xs.last())}
  else if xs.len()==3 {numbering("1.1",xs.at(1),xs.last())}
  else {numbering("（1）",xs.last())}
 })
 show heading:it=>{
  let index=if it.numbering==none {[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
  let s=(15pt,14pt,12pt).at(calc.min(it.level - 1,2))
  let top=if it.level==1 {15.6pt}else if it.level <= 3 {7.8pt}else{0pt}
  block(sticky:true,width:100%,above:top,below:if it.level==1 {7.8pt}else{0pt},{
   set par(first-line-indent:0pt,leading:11.4pt)
   set text(overhang:false)
   tx([#index#if it.level==3 {h(.4em)}#it.body],s:s,f:if it.level < 4 {black}else{song},w:if it.level==3 {"regular"}else{"bold"})
  })
 }
 show raw.where(block:true):oni-raw-block
 set figure(gap:5.25pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
 show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
 show figure.caption:set text(font:song,size:10.5pt,weight:"bold",top-edge:10.5pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
 show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,[#it.supplement #if it.numbering!=none {counter(figure.where(kind:it.kind)).display(it.numbering)} #it.body]))
 show table.cell:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
 let clean=(x,y)=>none
 set table(stroke:clean,align:center+horizon,inset:4pt)
 let done=(x,y)=>none
 show table:it=>if it.stroke==done {it}else{context {
  let first=here().page()
  let hdr=it.children.find(x=>x.func()==table.header)
  if hdr==none {block(breakable:true,stroke:(top:1pt,bottom:1pt),it)}
  else{
   let marker=context{
    if here().page() > first{
     let nums=query(figure.where(kind:table)).filter(f=>f.location().page() <= first)
     if nums.len()>0 {
      let target=nums.last()
      let n=numbering(target.numbering,..counter(figure.where(kind:table)).at(target.location()))
      block(width:100%,inset:(bottom:5pt),align(right,tx([续表#n],s:10.5pt,w:"bold")))
     }
    }
   }
   let header=table.header(table.cell(colspan:it.columns.len(),inset:0pt,marker),table.hline(stroke:1pt),..hdr.children,table.hline(stroke:.75pt),repeat:true)
   table(columns:it.columns,align:it.align,inset:it.inset,stroke:done,..it.children.map(x=>if x==hdr {header}else{x}),table.hline(stroke:1pt))
  }
 }}
 set math.equation(numbering:"(1)")
 v(15.6pt)
 slots.body
 if slots.at("bibliography",default:none) not in (none,[]) {
  heading(numbering:none,level:1,[五、主要参考文献])
  set text(font:song,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  { {set par(first-line-indent:0pt,leading:10.5pt,spacing:10.5pt);slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:10.5pt,entry-spacing:10.5pt)}}
 }
 context {
  let opinion=get("assessment",private:true).split("\n").map(x=>[#x]).join(parbreak())
  let h=measure(opinion,width:415pt).height
  block(width:100%,breakable:h > 550pt,{
   heading(numbering:none,level:1,[六、系（教研室）评议意见])
   if opinion!=[] {opinion}else{v(39pt)}
   block(width:100%,breakable:false,{
    align(right,[评议人：　　　　　])
    v(14pt)
    align(right,[　　　年　　月　　日])
   })
  })
 }
}

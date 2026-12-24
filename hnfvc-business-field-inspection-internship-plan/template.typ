#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let teachers=if named {meta.authors.map(a=>a.name)}else{()}
 let get(k,priv:false)={
  let v=meta.at(k,default:none)
  if v==none or (priv and not named) {""}else{str(v)}
 }
 let cn=(..latin-sans,..zh-sans).dedup()
 set document(title:meta.title,author:teachers)
 set page(paper:"a4",margin:(left:59pt,right:76pt,top:66pt,bottom:45pt),header:none,footer:none,numbering:none)
 set text(font:cn,size:14pt,lang:"zh",top-edge:14pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,justify:false,leading:17.2pt,spacing:17.2pt)
 set heading(numbering:"1.1")
 show heading:set block(above:6pt,below:5pt)
 set math.equation(numbering:"(1)")
 let boxed(x)=block(width:100%,above:0pt,below:0pt,x)
 let dated=if get("issued_date",priv:true)=="" {[　年　月　日]}else{get("issued_date",priv:true)}
 boxed(align(center,text(font:zh-sans,size:22pt,weight:"bold",[河南林业职业学院教学实习计划表])))
 v(20pt)
 boxed(align(center,[#get("year") 学年第 #get("term") 学期　 第#get("week")周　 #dated]))
 v(10pt)
 boxed(grid(columns:(1fr,1fr,1.25fr),column-gutter:10pt,
  [学院　商务学院],[专业　#get("major",priv:true)],[班级　#get("student_class",priv:true)]))
 v(10pt)
 let rows=get("plan_rows",priv:true).split("\n").filter(s=>s!="").map(s=>{
  let cells=s.split("｜")
  let used=if cells.len()>5 {cells.slice(0,5)+(cells.slice(5).join("｜"),)}else{cells}
  range(6).map(i=>used.at(i,default:""))
 })
 let n=calc.max(rows.len(),5)
 let span(n,x)=table.cell(colspan:n,x)
 let widths=(44.7pt,44pt,68.4pt,114.9pt,87.4pt,52pt,1fr)
 let sign=grid(columns:(1fr,1fr),column-gutter:16pt,[教研室主任签字：],[学院院长签字：])
 let note(x,sticky:false)=block(width:100%,sticky:sticky,inset:(left:64pt),above:0pt,below:0pt,x)
 let base=(55pt,62.75pt,56.55pt,63.75pt,62.55pt)
 let wrap-notes(x)={
  show regex("[A-Za-z0-9-]{6,}"): it=>{
   let chars=it.text.clusters()
   range(0,chars.len(),step:3).map(i=>text(chars.slice(i,calc.min(i+3,chars.len())).join())).join(linebreak())
  }
  block(width:39pt,text(overhang:false,x))
 }
 let schedule-cells=range(n).map(i=>{
  let r=rows.at(i,default:("","","","","",""))
  (r.at(0),r.at(1),table.cell(colspan:2,align:left+horizon,breakable:true,
    block(width:100%,above:0pt,below:0pt,{
     context {
      let words=text(r.at(2))
      let used=if r.at(2)=="" {0pt}else{measure(block(width:177pt,words)).height}
      words
      let room=base.at(i,default:55pt) - 8pt - used
      if room > 0pt {v(room)}
     }
    })),r.at(3),r.at(4),table.cell(inset:(x:2pt,y:4pt), wrap-notes(r.at(5))))
 })
 {
  set par(leading:9pt,spacing:9pt)
  table(columns:widths,stroke:.5pt,align:center+horizon,inset:(x:3pt,y:4pt),
   rows:(auto,auto,31.45pt,..range(n).map(i=>auto)),
   span(2,block(height:25.2pt,align(center+horizon,[实习课程]))),span(2,get("course")),[指导教师],span(2,teachers.join("、")),
   [经费预算],get("budget",priv:true),[用车时间],get("vehicle_time",priv:true),[出车地点],span(2,get("departure",priv:true)),
   [日期],[星期],span(2,[实习项目]),[地点],[节次],[备注],
   ..schedule-cells.flatten())
 }
 v(8pt)
 {
  set text(font:zh-kai,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
  note([#text(font:zh-sans,[注：])1.实习教师在每学期第三周前填好本表报各学院(部)；])
  v(2pt)
  note([2.本表一式二份，实习教师、学院(部)各存一份；])
  v(2pt)
  note([3.实习地点原则上要选在学校的实习基地内；])
  v(2pt)
  note([4.实习地点公交车能到达的原则上乘坐公交车。],sticky:true)
 }
 v(9pt)
 note(sign)
 if slots.body!=[] or (slots.bibliography not in (none,[])) or "appendix" in slots {
  pagebreak(weak:true)
  slots.body
  if (slots.bibliography not in (none,[])) {
   block(sticky:true,above:8pt,below:4pt,text(weight:"bold",[参考文献]))
   render-bib(slots.at("bib_manual", default: none), leading: 9pt, entry-spacing: 9pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:9pt,entry-spacing:9pt)}
  }
  if "appendix" in slots {slots.appendix}
 }
}

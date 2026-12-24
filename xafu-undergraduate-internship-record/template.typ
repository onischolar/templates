#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      set block(above: step, below: step);it
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 show:oni-academic-defaults
 let named=not meta.is_blind
 let names=if named {meta.authors.map(a=>a.name)}else{()}
 let field(k,private:true)={
  let v=meta.at(k,default:none)
  if v==none or (private and not named) {[]}else{str(v).split("\n").map(x=>[#x]).join(parbreak())}
 }
 let fonts=(..latin-serif,..zh-serif).dedup()
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(x:65.4pt,top:101.9pt,bottom:67pt),header:none,footer:none,numbering:none)
 set text(font:fonts,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt,justify:false)
 set heading(numbering:"1.1")
 show heading:set block(above:5pt,below:3pt)
 show heading:set text(font:zh-serif,size:12pt,weight:"bold")
 set math.equation(numbering:"(1)")
 let title(x)=block(width:100%,above:0pt,below:0pt,align(center,text(font:zh-serif,size:16pt,weight:"bold",top-edge:16pt,bottom-edge:0pt,x)))
 let kind=meta.at("practice_type",default:"unset")
 let check(k)=box(width:8pt,height:8pt,baseline:8%,stroke:.55pt,if kind==k {align(center+horizon,text(size:8pt,[✓]))})
 let choice=[#check("observe")#h(4pt)认识实习#linebreak()#check("professional")#h(4pt)专业实习]
 let table-rule=.48pt
 let span(n,x)=table.cell(colspan:n,x)
 let middle=(x,y)=>center+horizon
 let work=field("practice_work",private:false)
 let report=block(width:100%,above:0pt,below:0pt,{
  [实习小结（实习基本情况、收获与体会，字数不少于500字）]
  parbreak()
  slots.body
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
   block(above:6pt,below:3pt,[参考文献])
   manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries,leading:3.6pt,entry-spacing:3.6pt)
  }
  if "appendix" in slots {slots.appendix}
 })
 let suggestions=[对本次实习的意见与建议：#parbreak()#field("practice_feedback",private:false)]
 let minimum(h,x)=context {
  let m=measure(block(width:453pt,above:0pt,below:0pt,x)).height
  x
  if h>m {v(h - m)}
 }
 title([西安翻译学院实习记录表])
 v(7.8pt)
 table(columns:(45.8pt,123.4pt,46.2pt,115.6pt,46.1pt,86.8pt),rows:(auto,auto,auto,auto),inset:(x:5pt,y:3pt),
  stroke:table-rule,align:middle,
  [学院],block(height:30.7pt,align(center+horizon,field("school_unit"))),[专业],field("major"),[年级],field("year_group"),
  [班级],block(height:30.7pt,align(center+horizon,field("student_class"))),[姓名],names.join("、"),[学号],field("student_id"),
  [实习#linebreak()时间],block(height:30.7pt,align(center+horizon,field("practice_dates"))),[实习#linebreak()单位],field("practice_unit"),[实习#linebreak()类型],choice,
  [实习#linebreak()内容],table.cell(colspan:5,align:left+horizon,breakable:true,
   block(above:0pt,below:0pt,{work; if work==[] {v(30.7pt)}})),
 )
 block(width:100%,above:0pt,below:0pt,stroke:(left:table-rule,right:table-rule,bottom:table-rule),inset:(x:5pt,y:3pt),breakable:true,
  minimum(385.6pt,report))
 block(width:100%,above:0pt,below:0pt,stroke:(left:table-rule,right:table-rule,bottom:table-rule),inset:(x:5pt,y:3pt),breakable:true,
  minimum(99.5pt,suggestions))
}

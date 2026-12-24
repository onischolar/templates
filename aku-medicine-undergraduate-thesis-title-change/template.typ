#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 show:oni-academic-defaults
 let named=not meta.is_blind
 let names=if named {meta.authors.map(a=>a.name)}else{()}
 let pull(k,private:false)={let d=meta.at(k,default:none);if d==none or (not named and private){""}else{str(d)}}
 let f=(..latin-serif,..zh-serif).dedup()
 let t(body,size:12pt,font:f,bold:false)=text(font:font,weight:if bold {"bold"}else{"regular"},size:size,top-edge:size,bottom-edge:0pt,[#body])
 let fixed-row(lbl,h)=grid(columns:(1fr,0pt),align:left+horizon,t(lbl),box(height:h,width:0pt))
 let sig(lbl,dx,day,gap)=block(width:100%,breakable:false,above:0pt,below:0pt)[
  #pad(left:dx,t(lbl))
  #v(gap)
  #pad(left:day,grid(columns:(30pt,36pt,1fr),t([年]),t([月]),t([日])))
 ]
 let opinion(lbl,k,role,x,top,bottom,step:17.7pt,day:357.2pt)=block(width:100%,breakable:true,above:0pt,below:0pt)[
  #v(top)#block(sticky:true,above:0pt,below:0pt,t(lbl))
  #let actual=pull(k,private:true)
  #if actual!="" {block(sticky:true,above:0pt,below:0pt,t(actual))}
  #v(if actual=="" {step}else{0pt})#sig(role,x,day,19.2pt)#v(bottom)
 ]
 set page(paper:"a4",margin:(left:74pt,right:75.3pt,top:83.4pt,bottom:70.85pt),header:none,footer:none,numbering:none)
 set document(title:meta.title,author:names)
 set text(font:f,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
 let ttop(x)=t(x,size:15.9pt,font:zh-sans,bold:true)
 block(width:100%,above:0pt,below:0pt,pad(left:5.4pt,t([附件二：],bold:true)))
 v(7.4pt)
 block(width:100%,above:0pt,below:0pt,align(center,ttop([安康学院])))
 v(17.3pt)
 block(width:100%,above:0pt,below:0pt,align(center,ttop([毕业论文（设计）题目变更申请表])))
 v(17.4pt)
 set heading(numbering:"1.1")
 set math.equation(numbering:"(1)")
 show raw.where(block:true):oni-raw-block
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 block(width:100%,above:0pt,below:0pt,breakable:true,table(columns:(48.55pt,64.95pt,62.9pt,81pt,67.8pt,1fr),inset:(x:5.4pt,y:0pt),stroke:1pt,align:left+top,
  table.cell(align:center+horizon,grid(columns:(1fr,0pt),align:center+horizon,t([学　号]),box(width:0pt,height:29.2pt))),
  table.cell(align:center+horizon,t(pull("student_id",private:true))),table.cell(align:center+horizon,t([学生姓名])),table.cell(align:center+horizon,t(names.join("、"))),table.cell(align:center+horizon,t([所在院系])),table.cell(align:center+horizon,t(pull("department",private:true))),
  table.cell(colspan:2,align:left+horizon,fixed-row([原选题题目],25.25pt)),table.cell(colspan:4,align:left+horizon,t(pull("original_title"))),
  table.cell(colspan:2,align:left+horizon,fixed-row([拟变更题目],26.05pt)),table.cell(colspan:4,align:left+horizon,t(if pull("new_title")!="" {pull("new_title")}else{meta.title})),
  table.cell(colspan:6,breakable:true,block(width:100%,breakable:true)[
   #v(1pt)#t([申请变更题目理由：])
   #parbreak()#let reason={slots.body;
   if (slots.bibliography not in (none,[])) {block(sticky:true,[参考文献]);render-bib(slots.at("bib_manual", default: none), leading: 6pt, entry-spacing: 6pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:6pt,entry-spacing:6pt)}}
   if "appendix" in slots {slots.appendix}}
   #context{let used=measure(reason,width:434pt).height;reason;v(calc.max(8pt,97pt-used))}#sig([学生（签字）：],223.6pt,288.9pt,11.4pt)#v(34.7pt)
  ]),
  table.cell(colspan:6,breakable:true,opinion([指导教师意见：],"advisor_opinion",[指导教师（签字：）],244.6pt,7pt,15.3pt)),
  table.cell(colspan:6,breakable:true,opinion([教学系意见：],"department_opinion",[系主任（签字：）],259.6pt,3pt,8.0pt,step:14.0pt)),
  table.cell(colspan:6,breakable:true,opinion([二级学院意见：],"faculty_opinion",[二级学院分管领导（签字：）],243pt,8pt,16pt,day:351.2pt)),
 ))
 block(above:1.2pt,below:0pt,pad(left:5.4pt,t([本表一式两份，二级学院、教务处各存一份。],font:zh-kai)))
}

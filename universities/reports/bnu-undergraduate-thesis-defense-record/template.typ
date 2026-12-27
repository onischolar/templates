#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  if manual != none {
    set par(first-line-indent: 0pt)
    set par(hanging-indent: hanging-indent) if mode == "hanging"
    set par(leading: leading) if leading != auto
    set par(spacing: entry-spacing) if entry-spacing != auto
    manual
  }
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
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
 let names=if meta.is_blind {()}else{meta.authors.map(a=>a.name)}
 let field(k)=if meta.is_blind {""}else { let x=meta.at(k,default:none); if x==none {""}else{str(x)} }
 let fonts=(..latin-serif,..zh-serif).dedup()
 let t(it,s:10.5pt)=text(font:fonts,size:s,top-edge:s,bottom-edge:0pt,[#it])
 let r(it,h:22.2pt)=grid(columns:(1fr,0pt),align:center+horizon,t(it),box(width:0pt,height:h))
 let c(n,it,align:center+horizon)=table.cell(colspan:n,align:align,it)
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(left:72pt,right:55pt,top:67.5pt,bottom:96pt),header:none,footer:none,numbering:none)
 set text(font:fonts,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:3.15pt,spacing:3.15pt)
 block(width:100%,above:0pt,below:0pt)[#align(center,move(dx:0pt,text(font:zh-sans,weight:"bold",size:16pt,top-edge:16pt,bottom-edge:0pt,[北京师范大学本科生毕业论文（设计）答辩记录表])))]
 v(11.7pt)
 let rule=.5pt
 block(width:100%,above:0pt,below:0pt,breakable:false,table(columns:(67.6pt,69.1pt,68.9pt,69.4pt,68.7pt,1fr),stroke:rule,inset:0pt,align:center+horizon,
  r([论文题目]),c(5,pad(x:5pt,t(meta.title)),align:left+horizon),
  r([学生姓名]),c(2,t(names.join("、"))),t([学　号]),c(2,t(field("student_id"))),
  r([所在部院系]),c(2,t(field("department"))),t([专　业]),c(2,t(field("major"))),
  r([指导教师姓名]),t(field("advisor")),t([指导教师职称]),t(field("advisor_rank")),t([指导教师单位]),t(field("advisor_unit")),
  r([答辩小组成员],h:22.3pt),c(5,t(field("committee"))),
 ))
 show raw.where(block:true):oni-raw-block
 set heading(numbering:"1.1")
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 block(width:100%,breakable:true,above:0pt,below:0pt,table(columns:(25.4pt,1fr),inset:0pt,stroke:rule,
  table.hline(y:0,stroke:none),
  table.cell(align:center+top,breakable:true,place(top+center,dy:131.0pt,block[
   #for (i,ch) in ("答","辩","过","程","简","要","记","录").enumerate() {if i>0 {v(25.65pt)}; block(above:0pt,below:0pt,t(ch))}
  ])),
  table.cell(align:top+left,breakable:true,block(breakable:true)[
   #pad(x:5.3pt,top:0.4pt,block(breakable:true)[
    #t([答辩记录须包含：论文内容概述、答辩小组提出的关键问题及学生回答、答辩小组对论文的建议和评价。],s:9pt)
    #parbreak()
    #{
     set par(spacing: 7.15pt)
     set block(spacing: 8pt)
     slots.body
    }
    #if (slots.at("bibliography",default:none) not in (none,[],[ ])) {block(sticky:true,[参考文献]);manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries,leading:3.15pt,entry-spacing:3.15pt)}
    #if "appendix" in slots {
     set par(spacing: 7.15pt)
     set block(spacing: 8pt)
     slots.appendix
    }
   ])
   #v(1fr)
   #block(width:100%,breakable:false)[
    #pad(left:179.8pt)[#t([记录员签字：])#box(line(length:60.2pt,stroke:.45pt)) #v(16.7pt)
    #t([答辩小组组长签字：])#box(line(length:65.8pt,stroke:.45pt))]
    #v(24.5pt)
    #pad(left:292.2pt,t([20　年　　月　　日]))
    #v(6.1pt)
    #place(bottom+left,dx:-26.1pt,dy:12.5pt,t([注：此表装订到毕业论文中。]))
   ]
  ]),
 ))
}

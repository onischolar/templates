#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=str(meta.at(k,default:""))
  let pr(k)=if named {g(k)} else {""}
  let song=zh-serif+latin-serif
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:28.5mm,right:17mm,top:25mm,bottom:20mm))
  set text(font:song,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:11.5pt,spacing:11.5pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading: set text(font:zh-sans+latin-sans,size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  align(center,text(size:22pt,weight:"bold")[华北电力大学实习报告书])
  v(14pt)
  {
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    table(columns:(28.5mm,1.1fr,19.5mm,1.1fr,25mm,.8fr),stroke:.5pt,inset:5pt,align:center+horizon,
      [学生姓名],names.join("、"),[性　别],pr("gender"),[成　绩],[],
      [实习名称],if g("internship")!="" {g("internship")} else {meta.title},[实习班级],pr("class_group"),[实习周数],g("weeks"),
      [带队教师],pr("supervisor"),[实习单位],pr("employer"),[地　点],pr("site"))
  }
  block(width:100%,above:0pt,below:0pt,breakable:true,stroke:.5pt,inset:0pt,{
    block(width:100%,inset:4pt,[
      说明：此表为学生如实填写实习过程中的收获和问题反馈，以便老师和学校能够更好提高实习质量。
    ])
    let report={
      if slots.at("body",default:none)!=none {slots.body}
      if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
        heading(level:1,numbering:none)[参考文献]
        render-bib(slots.bibliography,size:10.5pt,leading:6pt,entry-spacing:6pt)
      }
      if slots.at("appendix",default:none)!=none {slots.appendix}
    }
    block(inset:5pt,context {
      let h=measure(report,width:164.5mm - 10pt).height
      report
      if h < 463pt {v(463pt - h)}
    })
  })
}

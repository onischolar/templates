#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let g(k)=meta.at(k,default:"")
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let ns=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let sf=(..latin-serif,..zh-serif)

  let t(x,size:16pt,font:sf,b:false)=text(x,font:font,size:size,weight:if b{"bold"}else{"regular"})
  let p=(paper:"a4",margin:(x:31.8mm,y:25.4mm),header:none,footer:none)
  set document(title:meta.title,author:ns)
  set page(..p)
  set text(font:sf,size:16pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:14pt,spacing:14pt,first-line-indent:(amount:2em,all:true),justify:true)
  page(..p,{
    set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
    v(23.4pt)
    align(center,image("wordmark.png",width:306pt))
    v(84pt)
    align(center,pad(right:12pt,image("emblem.png",width:85pt)))
    v(24.5pt);align(center,t([研究生专业实践报告],size:26pt,b:true))
    v(68pt)
    let field(c)=block(width:100%,stroke:(bottom:.65pt),inset:(bottom:1pt),t(c))
    align(center,block(width:330pt,grid(columns:(112pt,1fr),row-gutter:19pt,align:left+bottom,
      t([学号与姓名],b:true),field([#safe("student_id")　#ns.join("、")]),
      t([专业学位类别],b:true),field([应用心理硕士]),
      t([专业学位领域],b:true),field(g("degree_area")),
      t([学院(系)],b:true),field([心理与行为科学系]),
      t([实践单位],b:true),field(safe("site")),
      t([实践时间],b:true),field(g("period")),
      t([提交日期],b:true),field(g("date")))))
  })
  v(117pt)
  let number(..v)={
    let a=v.pos()
    if a.len()==1{numbering("一、",..a)}else if a.len()==2{numbering("1、",a.last())}else{numbering("1.1",..a)}
  }
  set heading(numbering:number)
  show heading:h=>context{
    let q=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.2em)]}
    block(sticky:true,above:8pt,below:6pt,t(q+h.body))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let sect(k,x,l)=if has(k){heading(x,level:l);s(k)}
  let practice=(("diary",[实践日志（摘选）]),("project",[实践项目／课题专题介绍]),("evaluation",[实践单位评价]))
  let outcomes=(("contribution",[对学位论文贡献]),("research",[研究成果]),("benefits",[取得的经济和社会效益]))
  sect("overview",[专业实践概况],1)
  if has("body") or practice.any(x=>has(x.first())){
    heading([专业实践内容]);if has("body"){s("body")}
    for (k,h) in practice{sect(k,h,2)}
  }
  if outcomes.any(x=>has(x.first())){
    heading([专业实践成效]);for (k,h) in outcomes{sect(k,h,2)}
  }
  sect("reflection",[心得体会],1)
  if has("bibliography") and (slots.at("bibliography",default:none) not in (none,[],[ ])){
    heading([参考文献],numbering:none);render-bib(s("bibliography"),size:12pt,leading:8pt,entry-spacing:8pt)
  }
  if has("appendix"){heading([附录],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let g(k)=str(meta.at(k,default:""))
  let n=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let sf=(..latin-serif,..zh-serif)
  let hf=(..latin-serif,..zh-sans)
  let paper=(paper:"a4",margin:(x:77pt,y:72pt),header:none,footer:none)
  let tx(x,size:14pt,font:sf,b:false)=text(x,size:size,font:font,weight:if b{"bold"}else{"regular"})
  let label(c)=block(sticky:true,above:0pt,below:4pt,tx(c))
  let job(label_,k,space)={
    label(label_);line(length:100%,stroke:.5pt);v(3pt)
    grid(columns:(0pt,1fr),align:left+top,box(width:0pt,height:space),if has(k){s(k)}else{[]})
  }
  set document(title:meta.title,author:n)
  set page(..paper)
  set text(font:sf,size:14pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:7.4pt,spacing:7.4pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:h=>context{
    let p=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.7em)]}
    block(sticky:true,above:8pt,below:7pt,strong(p+h.body))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(leading:5pt,spacing:5pt)
  let ruled(x)=block(width:100%,stroke:(bottom:.7pt),inset:(bottom:2pt),tx(x,size:16pt))
  page(..paper,{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    v(135pt);align(center,tx([毕业设计（论文）任务书],size:36pt,font:hf,b:true));v(110pt)
    align(center,block(width:293pt,grid(columns:(91pt,1fr),row-gutter:12pt,align:left+bottom,
      tx([学　　院：],size:16pt),ruled(g("school")),
      tx([专　　业：],size:16pt),ruled(g("major")),
      tx([学　　号：],size:16pt),ruled(safe("student_id")),
      tx([姓　　名：],size:16pt),ruled(n.join("、")),
      tx([题　　目：],size:16pt),ruled(meta.title),
      tx([指导教师：],size:16pt),ruled(safe("supervisor")))))
    v(1fr);align(center,tx([日期：#if g("date")==""{[年　月　日]}else{g("date")}],size:16pt));v(28pt)
  })
  let span(c)=table.cell(colspan:4,c)
  table(columns:(82pt,1fr,70pt,1fr),stroke:.65pt,inset:(x:5pt,y:6pt),align:left+top,
    [学生姓名],n.join("、"),[专业],g("major"),
    span([毕业设计（论文）题目：#meta.title]),
    span(job([一、毕业设计（论文）课题的研究意义],"rationale",158pt)),
    span(job([二、毕业设计（论文）课题的主要研究内容],"body",305pt)))
  pagebreak(weak:true);v(36pt)
  table(columns:(1fr,),align:left+top,inset:6pt,stroke:.65pt,
    job([三、对毕业设计（论文）课题成果的要求],"outcomes",287pt),
    ..(if not meta.is_blind{({
      job([四、专业审查意见：],"faculty-opinion",120pt)
      block(width:100%,breakable:false,{
        align(center,[专业负责人：　　　　]);v(14pt);align(left,[　　年　　　月　　　日])
      })
    },)}else{()}))
  if has("bibliography") and slots.at("bib_entries",default:()).len()>0{
    heading([参考文献],numbering:none);render-bib(s("bibliography"),size:11pt,leading:6pt,entry-spacing:6pt)
  }
  if has("appendix"){heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}

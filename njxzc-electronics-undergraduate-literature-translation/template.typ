#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let g(k)=meta.at(k,default:"")
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let f=(..latin-serif,..zh-serif)
  let paper=(paper:"a4",margin:(x:31.75mm,y:25.4mm))
  let t(c,size:12pt,b:false)=text(c,size:size,font:f,weight:if b{"bold"}else{"regular"})
  let title(c,size:18pt)=align(center,t(c,size:size,b:true))
  let pb()=pagebreak(weak:true)
  let rule(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),align(center,t(c,size:15pt)))
  set document(title:meta.title,author:names)
  set text(font:f,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
  set page(..paper,header:none,footer:none)
  page(..paper,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    v(28mm);title([南京晓庄学院],size:27pt);v(11mm);title([毕业设计（论文）外文资料翻译],size:21pt);v(27mm)
    align(center,block(width:111mm,grid(columns:(31mm,1fr),column-gutter:2mm,row-gutter:14pt,align:left+bottom,
      t([学　　院：],size:15pt),rule([电子工程学院]),t([专　　业：],size:15pt),rule(g("major")),
      t([姓　　名：],size:15pt),rule(names.join("、")),t([学　　号：],size:15pt),rule(if meta.is_blind{""}else{g("student_id")}),
      t([外文出处：],size:15pt),rule(g("original_reference")))))
    v(24mm);[附　件：1. 外文资料翻译译文；2. 外文原文。]
  })
  if not meta.is_blind{
    block(width:100%,stroke:.5pt,inset:7pt,breakable:true,{
      [指导教师评语：];v(12pt);if has("advisor-opinion"){s("advisor-opinion")}else{v(30mm)}
      align(right,[签名：　　　　　　　　]);v(8pt)
      align(right,if g("writing_date")==""{[年　　月　　日]}else{g("writing_date")})
    })
  }
  set heading(numbering:"1.1")
  show heading:h=>context{
    let p=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.7em)]}
    block(sticky:true,above:10pt,below:6pt,strong(p+h.body))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  heading([附件 1：外文资料翻译译文],numbering:none);v(9pt);title(meta.title)
  v(9pt);s("body")
  if has("bibliography") and (slots.at("bibliography",default:none) not in (none,[],[ ])){
    heading([参考文献],numbering:none);render-bib(s("bibliography"),size:10.5pt,leading:6pt,entry-spacing:6pt)
  }
  if has("appendix"){heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
  if g("original_pdf")!=""{
    pb();heading([附件 2：外文原文],numbering:none)
    oni-embed-pdf-pages(g("original_pdf"),pages:range(1,1+calc.floor(calc.max(1,meta.at("original_pages",default:1)))))
  }
}

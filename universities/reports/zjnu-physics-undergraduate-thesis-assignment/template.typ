#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=str(meta.at(k,default:""))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let n=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let en=g("form_language")=="en"
  let l(z,e)=if en{e}else{z}
  let f=(..latin-serif,..zh-serif)
  let folio=context align(center,text(counter(page).display("1"),font:latin-serif,size:10.5pt))
  let span(c,edge:(left:.65pt,right:.65pt),inset:4pt)=table.cell(colspan:4,stroke:edge,inset:inset,align:left+top,c)
  let hdr(c)=block(width:100%,sticky:true,above:0pt,below:3pt,strong(c))
  let field(h,k,min:22pt)={
    hdr(h);if has(k){s(k)}else{v(min)}
  }
  let info=(
    l([学　院],[College]),l([物理与电子信息工程学院],[College of Physics and Electronic Information Engineering]),l([专业],[Major]),g("major"),
    l([学生姓名],[Name]),n.join(l("、",", ")),l([学号],[Student No.]),safe("student_id"),
    l([指导教师],[Supervisor]),safe("supervisor"),l([职称],[Academic Title]),safe("supervisor_rank"),
    l([合作导师],[Co-Supervisor]),safe("co_supervisor"),l([职称],[Academic Title]),safe("co_rank"))
  set document(title:meta.title,author:n)
  set page(paper:"a4",margin:(left:l(87.8pt,90pt),right:90pt,top:72pt,bottom:72pt),header:none,footer:folio)
  set text(font:f,lang:l("zh","en"),size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:h=>context{
    let q=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.6em)]}
    block(sticky:true,above:7pt,below:6pt,strong(q+h.body))
  }
  show figure.where(kind:image):set figure(supplement:l([图],[Fig.]))
  show figure.where(kind:table):set figure(supplement:l([表],[Table]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(leading:4pt,spacing:4pt)
  v(l(10pt,4pt));align(center,text(l([浙江师范大学本科毕业论文(设计)任务书],[Program Description of Graduation Thesis(Design)]),size:16pt,weight:"bold"));v(4pt)
  table(columns:(l(65pt,87pt),1.25fr,l(68pt,73pt),1fr),stroke:.65pt,align:left+horizon,inset:(x:4pt,y:3.2pt),
    ..info,
    span(strong(l([一、论文题目：],[I. Title of the Design (Thesis):]))+meta.title,edge:.65pt),
    span(field(l([二、论文的研究内容和任务要求],[II. Main Contents and Requirement]),"body",min:l(141pt,58pt))),
    span(field(l([三、进度安排],[III. Arrangement Schedule]),"schedule",min:l(91pt,58pt))),
    span({
      hdr(l([四、主要参考资料],[IV. References]))
      if has("reading"){s("reading")}
      if has("bibliography") and slots.at("bibliography",default:none) not in (none,[]){
        render-bib(s("bibliography"),size:10.5pt,leading:6pt,entry-spacing:6pt)
      }else if not has("reading"){v(l(130pt,58pt))}
    }),
    span(block(width:100%,breakable:false,{
      if not meta.is_blind{
        grid(columns:(1fr,1fr),l([指导教师签名　　　　],[Supervisor (Signature):]),l([学生签名],[Student (Signature):]))
      }
      if not en{v(8pt);align(center,[年　 月　 日])}
    }),edge:(left:.65pt,right:.65pt,bottom:.65pt)))
  if has("appendix"){heading(l([附录],[Appendix]),numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}

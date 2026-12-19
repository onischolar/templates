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
  v(l(10pt,4pt));align(center,text(l([浙江师范大学本科毕业论文(设计)开题报告],[Dissertation Proposal of the Graduation Thesis (Design)]),size:l(16pt,14pt),weight:"bold"));v(4pt)
  let rows=(
    (l([一、选题背景和意义],[Ⅰ. Background and Significance about the Selection of the Topic]),"background",l(34pt,10pt)),
    (l([二、国内外研究现状、发展动态（文献综述）],[Ⅱ. Introduction to the Domestic and Overseas Researches and Developing Trend (Literature Review)]),"literature",34pt),
    (l([三、研究的内容及可行性分析],[Ⅲ. Contents and Feasibility Analysis of the Research]),"body",34pt),
    (l([四、论文拟解决的关键问题及难点],[Ⅳ. Main Problems and Difficulties to be Solved]),"difficulties",34pt),
    (l([五、研究方法],[Ⅴ. Research Methods]),"methods",l(34pt,19pt)),
    (l([六、论文的进度安排],[Ⅵ. Arrangement Schedule]),"schedule",l(34pt,17pt)),
  )
  table(columns:(l(64pt,88pt),1.2fr,l(70pt,87pt),1fr),stroke:.65pt,align:left+horizon,inset:(x:4pt,y:3pt),
    ..info,
    l([论文题目],[Title of the Design (Thesis)]),table.cell(colspan:3,meta.title),
    ..rows.map(((h,k,v_))=>span(field(h,k,min:v_))),
    span({
      hdr(l([七、主要参考文献],[Ⅶ. Main References]))
      if has("bibliography") and slots.at("bib_entries",default:()).len()>0{
        render-bib(s("bibliography"),size:10.5pt,leading:6pt,entry-spacing:6pt)
      }else{v(22pt)}
    },edge:if meta.is_blind{(left:.65pt,right:.65pt,bottom:.65pt)}else{(left:.65pt,right:.65pt)}),
    ..(if not meta.is_blind{(
      span({
        field(l([八、指导教师意见],[Ⅷ. Comments of the Supervisor]),"supervisor-opinion",min:40pt)
        block(width:100%,breakable:false,[#l([签名：　],[Supervisor (Signature):])#h(1fr)#l([年　 月　 日],[Date:])])
      }),
      span({
        field(l([九、开题审查小组意见],[Ⅸ. Suggestions of the Expert Panel:]),"panel-opinion",min:45pt)
        block(width:100%,breakable:false,[#l([开题审查小组组长签字：],[Transactors (Signature):])#h(1fr)#l([年　 月　 日],[Date:])])
      },edge:(left:.65pt,right:.65pt,bottom:.65pt)),
    )}else{()}))
  if has("appendix"){heading(l([附录],[Appendix]),numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}

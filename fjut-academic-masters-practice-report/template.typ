#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=str(meta.at(k,default:""))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let n=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let sf=(..latin-serif,..zh-serif)
  let hf=(..latin-serif,..zh-sans)
  let paper=(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none)
  let t(c,size:12pt,font:sf,b:false)=text(c,font:font,size:size,weight:if b{"bold"}else{"regular"})
  let mark(value,k,c)=[#if value==k{[■]}else{[□]}#c]
  let marks(v,opts)=opts.map(((k,x))=>mark(v,k,x)).join([　])
  let grade=marks(safe("grade"),(("excellent",[优秀]),("good",[良好]),("pass",[合格]),("fail",[不合格])))
  let sig(person)=block(width:100%,breakable:false,align(center,[
    #person 签名：　　　　　　　
    #v(5pt)
    年　　月　　日
  ]))
  let sum(k,h)=grid(columns:(0pt,1fr),align:left+top,box(width:0pt,height:h),if has(k){s(k)}else{[]})
  let center-title(c)=align(center,t(c,size:16pt,b:true))
  set document(title:meta.title,author:n)
  set page(..paper)
  set text(font:sf,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
  set heading(numbering:"1.1")
  show heading:h=>context{
    let q=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.6em)]}
    block(sticky:true,above:7pt,below:6pt,strong(q+h.body))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(leading:5pt,spacing:5pt)
  v(13pt);center-title([福建理工大学学术学位研究生实践总结报告]);v(12pt)
  let colspan(c)=table.cell(colspan:4,align:left+top,c)
  table(columns:(88pt,1fr,80pt,1fr),align:center+horizon,stroke:.65pt,inset:(x:5pt,y:3pt),
    t([研究生姓名],size:15pt),n.join("、"),t([年　级],size:15pt),g("cohort"),
    t([学　　号],size:15pt),safe("student_id"),t([导师姓名],size:15pt),safe("mentor"),
    colspan({
      t([实践总结报告])
      v(7pt);sum("body",268pt);v(3pt);align(center,t([(可续页)]))
    }),
    ..(if not meta.is_blind{(
      colspan({
        t([导师评语：],size:15pt);v(6pt);sum("mentor-opinion",38pt)
        v(5pt);sig([导师])
      }),
      colspan({
        t([成绩评定：],size:15pt);align(center,t(grade,size:15pt))
        v(5pt);sig([评定小组])
      }),
    )}else{()}))
  if not meta.is_blind{v(8pt);t([备注：评定小组至少由3名本学科硕士研究生导师组成。],size:14pt)}
  if has("bibliography") and slots.at("bibliography",default:none) not in (none,[]){
    heading([参考文献],numbering:none);render-bib(s("bibliography"),size:10.5pt,leading:6pt,entry-spacing:6pt)
  }
  if has("appendix"){heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}

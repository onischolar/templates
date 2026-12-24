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
  let hf=zh-strong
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
  v(3pt);align(center,tx([毕业设计（论文）中期检查表（学生）],size:20pt,font:hf,b:true));v(5pt)
  let span(c)=table.cell(colspan:4,align:left+top,c)
  table(columns:(65pt,1fr,80pt,1fr),stroke:.65pt,inset:(x:5pt,y:8.5pt),align:center+horizon,
    [姓名],n.join("、"),[学院],g("school"),
    [专业],g("major"),[学号],safe("student_id"),
    [题目],meta.title,[课题类型],g("topic_type"),
    span(job([一、毕业设计（论文）选题情况],"topic-status",61pt)),
    span(job([二、开题以来所做的具体工作和取得的进展或成果],"body",70pt)),
    span(job([三、下一步主要任务及进度安排],"schedule",73pt)),
    ..(if not meta.is_blind{(span(block(width:100%,breakable:has("supervisor-opinion"),{
      job([四、指导教师意见],"supervisor-opinion",if has("supervisor-opinion"){86pt}else{54pt})
      block(width:100%,breakable:false,[
        #align(right,[指导教师签字：　　　　　])
        #v(4pt)
        #align(right,[年　 月　 日　])
      ])
    })),)}else{()}))
  if slots.bibliography not in (none,[]){
    heading([参考文献],numbering:none);render-bib(s("bibliography"),size:11pt,leading:6pt,entry-spacing:6pt)
  }
  if has("appendix"){heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}

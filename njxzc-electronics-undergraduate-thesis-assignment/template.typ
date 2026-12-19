#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let g(k)=meta.at(k,default:"")
  let n=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let song=(..latin-serif,..zh-serif)
  let hei=(..latin-serif,..zh-sans)
  let b(c,size:12pt)=text(c,size:size,font:hei,weight:"bold")
  let box-height(c,h)=grid(columns:(0pt,1fr),align:left+top,box(width:0pt,height:h),c)
  set document(title:meta.title,author:n)
  set page(paper:"a4",margin:(left:26.5mm,right:21.8mm,top:28mm,bottom:24mm),header:none,footer:none)
  set text(font:song,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:10pt,spacing:10pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:h=>context{
    let q=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.7em)]}
    block(sticky:true,above:9pt,below:6pt,b(q+h.body))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:5pt,spacing:5pt)
  align(center,b([南京晓庄学院本科毕业设计（论文）任务书],size:16pt))
  v(8pt)
  grid(columns:(57%,1fr),inset:0pt,[#b([所属学院：]) 电子工程学院],[#b([专业：]) #g("major")])
  v(19pt)
  let label(t,c,h)=box-height({
    b(t)
    if c not in (none,[]){parbreak();c}
  },h)
  table(columns:(17%,36%,12%,1fr),stroke:.6pt,inset:(x:5pt,y:4pt),align:left+top,
    align(center,b([学生姓名])),n.join("、"),align(center,b([学号])),if meta.is_blind{[]}else{g("student_id")},
    table.cell(colspan:4,[#b([毕业设计（论文）题目：]) #meta.title]),
    table.cell(colspan:4,label([毕业设计（论文）主要内容：],s("body"),91pt)),
    table.cell(colspan:4,label([进度安排（注明毕业设计（论文）各工作阶段步骤、起止日期）：],s("schedule"),99pt)),
    table.cell(colspan:4,label([需要收集、阅读、整理、归纳的文献资料（建议不少于20篇，外文不少于三分之一）：],{
      if has("reading"){s("reading")}
      if has("bibliography") and slots.at("bib_entries",default:()).len()>0{
        if has("reading"){parbreak()}
        render-bib(s("bibliography"),size:10.5pt,leading:6pt,entry-spacing:6pt)
      }
    },255pt)),
    table.cell(colspan:4,block(width:100%,breakable:false,{
      b([指导教师签字：]);v(43pt)
      align(right,if g("date")==""{[年　 月　 日]}else{g("date")})
    })))
  if has("appendix"){pagebreak(weak:true);heading([附录],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}

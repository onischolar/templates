#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let g(k)=str(meta.at(k,default:""))
  let pr(k)=if meta.is_blind {""} else {g(k)}
  let s(k)=slots.at(k,default:none)
  let animal=g("college")=="animal"
  let song=zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:15mm,top:17mm,bottom:19mm))
  set text(font:song,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading: set text(font:hei,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  {
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    if animal and not meta.is_blind {
      align(right,block(width:64mm,text(size:12pt,[打分： #parbreak() 指导教师（签字）：__________])))
    }
    v(if animal and not meta.is_blind {20mm} else {34mm})
    align(center,text(font:hei,size:31pt,weight:"bold",if animal {[中国农业大学]} else {[资源与环境学院]}))
    v(6mm)
    align(center,text(font:hei,size:31pt,weight:"bold")[本科毕业论文开题报告])
    v(.65fr)
    let ff=(( [论文题目],meta.title),([专　　业],pr("major")),([班　　级],pr("class_group")),
      ([姓　　名],names.join("、")),([学　　号],pr("student_no")),([指导教师],pr("supervisor")),([职　　称],pr("rank")))
    align(center,block(width:124mm,text(size:16pt,grid(columns:(31mm,1fr),column-gutter:4mm,row-gutter:3.2mm,
      ..ff.map(f=>(f.first(),align(left,f.last()))).flatten()))))
    v(.55fr)
    align(center,text(font:hei,size:17pt,if animal {[中国农业大学动物科技学院]} else {[中国农业大学 #linebreak() 资源与环境学院]}))
    v(5mm)
    align(center,text(size:15pt,if g("date")!="" {g("date")} else {[年　　 月]}))
  }
  pagebreak(weak:true)
  let label(t)=block(sticky:true,breakable:false,above:6pt,below:5pt,text(font:hei,size:15pt,weight:"bold",t))
  let point(t,d)=if d!=none {block(sticky:true,breakable:false,text(weight:"bold",t));d}
  let frame(d)=block(width:100%,stroke:.5pt,inset:4pt,breakable:true,d)
  label([一、文献综述【以下各项均可加页，总字数3000字以上（不含参考文献）】])
  frame({
    point([1. 国内外研究现状与进展],s("literature"))
    point([2. 研究意义],s("significance"))
    if s("body")!=none {s("body")}
    if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      strong[参考文献：]
      render-bib(slots.bibliography,size:10.5pt,leading:7pt,entry-spacing:7pt)
    }
  })
  if ("objectives","methods","schedule","foundation").any(k=>s(k)!=none) {
    pagebreak(weak:true)
    label([二、研究的目标、内容【以下各项均可加页，总字数1000字以上】])
    frame({
      point([1. 研究目标与内容],s("objectives"))
      point([2. 研究方法],s("methods"))
      point([3. 研究进度],s("schedule"))
      point([4. 研究基础与条件],s("foundation"))
    })
  }
  if s("appendix")!=none {s("appendix")}
}

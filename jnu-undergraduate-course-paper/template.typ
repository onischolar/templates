#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,default:"")={let v=meta.at(k,default:default);if v==none{default}else{v}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ("",[],[ ],none)
  let blind=m("is_blind")==true
  let authors=if blind{()}else{m("authors",default:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
  let title=m("title")
  let zh=latin-serif+zh-serif
  let lead=18.5pt
  let tx(x,size:14pt,font:zh,bold:false)=text(x,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  let flush(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,flush(x))
  let br()=pagebreak(weak:true)
  let footer=context place(bottom,dy:-55.8pt,block(width:100%,mid(tx(str(here().page()),size:9pt,font:latin-serif))))
  set document(title:title,author:authors)
  set text(font:zh,lang:"zh",size:14pt,top-edge:.9em,bottom-edge:-.1em)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:2em,all:true),justify:true)
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:20mm),
    header:none,footer:footer,footer-descent:0pt)
  show raw.where(block:true):oni-raw-block
  let cov-rule(x,size:15pt)=block(width:100%,above:0pt,below:0pt,stroke:(bottom:.45pt),inset:(bottom:3pt),
    mid(tx(x,size:size)))
  if not blind{
    {
      set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
      v(44.6pt)
      mid(tx([暨#h(.5em)南#h(.5em)大#h(.5em)学],size:36pt,bold:true))
      v(38.5pt)
      mid(tx([本科生课程论文],size:36pt,bold:true))
      v(110pt)
      pad(left:25pt,right:23pt)[
        #grid(columns:(90pt,1fr),align:(left+top,center+top),tx([论文题目：],size:18pt,bold:true),cov-rule(title,size:18pt))
      ]
      v(62.6pt)
      pad(left:55pt,right:55pt)[
        #grid(columns:(75pt,1fr),row-gutter:14.6pt,align:(left+top,center+top),
          ..(([学　　院：],m("school")),([专　　业：],m("major")),([课程名称：],m("course")),([学生姓名：],authors.join("、")),
            ([学　　号：],m("student_id")),([指导教师：],m("instructor"))).map(((k,val))=>(tx(k,size:15pt,bold:true),cov-rule(val))).flatten())
      ]
      v(1fr)
      mid(tx(if has(m("completion_date")){m("completion_date")}else{[年　　月　　日]},bold:true))
      v(55.3pt)
    }
    br()
  }
  if has(title){mid(tx(title,size:18pt,bold:true));v(13pt)}
  if has(s("abstract")){
    flush(tx([[摘要]],bold:true))
    v(11.5pt)
    s("abstract")
    if has(m("keywords")){
      v(16pt)
      flush(tx([[关键词]],bold:true))
      v(11.5pt)
      block(width:100%,m("keywords").replace(regex("[,，;；]\\s*"),"；"))
    }
    v(26pt)
  }
  let hl=<jnu-course-head>
  let ap=<jnu-course-app>
  let nth(..args)={
    let a=args.pos()
    if a.len()>3{numbering("(1)",a.last())}else{a.map(str).join(".")}
  }
  let label-num(it)=context {
    if it.numbering!=none{numbering(nth,..counter(heading).at(it.location()))+h(.7em)}
  }
  let hdr(x,n:1)=block(sticky:true,above:if n==1{12pt}else{8pt},below:11.5pt,
    flush(tx(x,size:if n==1{15pt}else{14pt},bold:true)))
  set heading(numbering:nth)
  show heading:it=>hdr([
    #context[#metadata((idx:if it.level==1 and it.numbering!=none{counter(heading).at(it.location()).first()}else{0},ref:it.location()))<jnu-course-head>]
    #label-num(it)#it.body
  ],n:it.level)
  let tb=figure.where(kind:table)
  let im=figure.where(kind:image)
  let eq=math.equation.where(block:true)
  let prev(a,b)=a.page < b.page or (a.page==b.page and (a.y < b.y or (a.y==b.y and a.x < b.x)))
  let seq(sel,i,pos)={
    let app=query(ap).filter(x=>prev(x.location().position(),pos)).at(-1,default:none)
    let h=query(hl).filter(x=>x.value.idx>0 and prev(x.location().position(),pos)).at(-1,default:none)
    let cue=if app==none{h}else{app}
    if cue==none{str(i)}else{
      let p=if app==none{str(h.value.idx)}else{numbering("A",app.value)}
      let base=query(sel).filter(x=>prev(x.location().position(),cue.location().position())).len()
      p+"-"+str(i - base)
    }
  }
  show figure:set align(center)
  show tb:set figure(supplement:[表],numbering:i=>seq(tb,i,here().position()))
  show im:set figure(supplement:[图],numbering:i=>seq(im,i,here().position()))
  show tb:set figure.caption(position:top)
  set figure(gap:7pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:i=>[(式 #seq(eq,i,here().position()))],number-align:right+horizon)
  set table(align:center+horizon)
  let no-stroke=(x,y)=>none
  show table:t=>if t.stroke==no-stroke{t}else{
    let hd=t.children.find(x=>x.func()==table.header)
    let parts=if hd==none{(table.hline(stroke:.75pt),..t.children)}else{
      let rules=table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.5pt),repeat:hd.fields().at("repeat",default:true))
      t.children.map(x=>if x==hd{rules}else{x})
    }
    table(columns:t.columns,align:t.align,inset:t.inset,stroke:no-stroke,..parts,table.hline(stroke:.75pt))
  }
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
  set footnote.entry(gap:5pt)
  if has(s("body")){mid(tx([【正文】],size:18pt,bold:true));v(12pt);s("body")}
  let part(t,body)={block(sticky:true,above:18.5pt,below:11.5pt,width:100%,mid(tx(t,size:18pt,bold:true)));body}
  if has(s("bibliography")){part([参考文献],render-bib(s("bibliography"),size:14pt,leading:lead,entry-spacing:lead))}
  if has(s("appendix")){
    let a=counter("jnu-course-appendix")
    set heading(numbering:none)
    show heading.where(level:1):it=>{
      a.step()
      hdr(context[#metadata(a.get().first())<jnu-course-app>附录 #a.display("A")　#it.body])
    }
    s("appendix")
  }
  if not blind and has(s("acknowledgements")){part([致谢],s("acknowledgements"))}
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let rehead(source,body,level:1,outlined:true,bookmarked:auto,numbering:none)={
    if source==none {heading(level:level,numbering:numbering,outlined:outlined,bookmarked:bookmarked,body)}else{
      let fields=source.fields()
      let tag=fields.remove("label",default:none)
      let old-body=fields.remove("body")
      let old-depth=fields.remove("depth",default:none)
      fields.insert("level",level)
      fields.insert("numbering",numbering)
      fields.insert("outlined",outlined)
      if bookmarked!=auto{fields.insert("bookmarked",bookmarked)}
      let hd=heading(..fields,body)
      if tag==none{hd}else{[#hd#tag]}
    }
  }

  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let sheet=(paper:"a4",margin:(x:22mm,y:25.4mm))
  let leaf(data)=page(..sheet,header:none,footer:none,numbering:none,data)
  let new()=pagebreak(weak:true)
  let cen(t,n:16pt,font:black,w:"bold")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    text(t,font:font,size:n,weight:w)
  }))
  let kids(t)=if t.func()==[].func(){t.children}else{(t,)}
  let chapters=g("headings")
  let scheme(..ns)={
    let q=ns.pos()
    let n=q.last()
    let l=q.len()
    if chapters=="一、／（一）／1、／（1）"{
      numbering(("一、","（一）","1、","（1）","a)").at(l - 1,default:"a)"),n)
    }else if chapters=="章／节／一、／（一）"{
      numbering(("第一章","第一节","一、","（一）","1、").at(l - 1,default:"1、"),n)
    }else if l==1{numbering("第一章",n)}
    else{numbering("1.1.1.1",..q.slice(1))}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:0pt,justify:true)
  if not blind{leaf({
    set par(first-line-indent:0pt,justify:false,leading:7pt)
    v(16mm);align(center,image("school-mark.png",alt:"广西大学校徽及校名",width:107mm))
    v(18mm);cen([毕业设计（论文）],n:24pt)
    v(23mm);cen(underline(meta.title),n:26pt)
    v(1fr)
    let rs=(
      ([学　院],g("college")),([专　业],g("major")),([班　级],g("class_name")),
      ([学　号],g("student_id")),([姓　名],authors.join("、")),([指导教师],g("advisor")),
      ..(if g("coadvisor")!=""{(([校外导师],g("coadvisor")),)}else{()}),
    )
    align(center,block(width:73%,text(size:14pt,grid(columns:(6em,1fr),column-gutter:.5em,row-gutter:7pt,align:left+horizon,
      ..rs.map(((k,x))=>(k,block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt))[#x])).flatten()))))
    v(13mm);cen(g("cover_date"),n:14pt,font:face,w:"regular")
  })}
  let region(loc)={
    let b=query(<gxu-body>).at(0,default:none)
    if b!=none and loc.page()>=b.location().page(){"1"}else{"I"}
  }
  let folio(loc)=numbering(region(loc),..counter(page).at(loc))
  let chapter(loc)={
    let b=query(<gxu-body>).first().location()
    let hs=query(heading.where(level:1)).filter(h=>h.numbering!=none and h.location().page()>=b.page())
    let q=hs.filter(h=>h.location().page() <= loc.page()).at(-1,default:none)
    if q==none{(1,none)}else{(counter(heading).at(q.location()).first(),q)}
  }
  set heading(numbering:scheme)
  show heading:it=>context{
    let l=it.level
    let n=(18pt,15pt,14pt,12pt).at(l - 1,default:12pt)
    let f=if l <= 4{black}else{face}
    let label=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(1em)]}
    if it.numbering==none{cen(it.body)}
    else if l==1{block(above:20pt,below:20pt,sticky:true,cen([#label#it.body],n:n))}
    else{block(sticky:true,align(left,text([#label#it.body],font:f,size:n,weight:if l <= 4{"bold"}else{"regular"})))}
  }
  let title(t,listed:true)=heading(t,numbering:none,outlined:listed)
  let toc=context{
    for e in query(heading).filter(x=>x.outlined and x.level <= 2){
      let mark=if e.numbering==none{[]}else{[#numbering(e.numbering,..counter(heading).at(e.location()))#h(1em)]}
      block(above:8pt,link(e.location(),pad(left:(e.level - 1)*2em,[#mark#e.body #box(width:1fr,repeat[.]) #folio(e.location())])))
    }
  }
  set page(..sheet,header:none,footer:context cen(folio(here()),n:10.5pt,font:latin-serif,w:"regular"),footer-descent:7mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  counter(page).update(1)
  if "abstract" in slots{
    title([摘　要]);v(20pt);slots.abstract
    if meta.keywords_list.len()>0{v(20pt);[#h(2em)#text([关键词：],font:black,weight:"bold")#meta.keywords_list.join("　")]}
    new()
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    if g("title_en")!=""{cen(g("title_en"),n:16pt,font:latin-serif)}
    heading([ABSTRACT],numbering:none)
    v(20pt);slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{v(20pt);[#strong([Keywords: ])#meta.keywords_en_list.join("; ")]}
    new()
  }
  if "abstract" in slots or "abstract-en" in slots or kids(slots.body).any(x=>x.func()==heading){
    v(20pt);title([目　录],listed:false);v(20pt);{set par(first-line-indent:0pt);toc};new()
  }
  set page(header:context{
    let b=query(<gxu-body>).first().location()
    if here().page()>=b.page(){
      let x=chapter(here())
      let end=query(<gxu-end>).at(0,default:none)
      if x.at(1)!=none and (end==none or here().page() < end.location().page()){
        cen([#numbering(scheme,x.first()) #x.at(1).body],n:10.5pt,font:face,w:"regular")
        line(length:100%,stroke:.5pt)
      }
    }
  },header-ascent:3mm)
  counter(page).update(1);[#metadata(none)<gxu-body>];counter(heading).update(0)
  let counter-label(sel,n)=context{
    let all=query(sel)
    let loc=all.at(n - 1,default:none)
    if loc==none{[1-#n]}else{
      let bucket(l)={
        let a=query(<gxu-app-mark>).filter(x=>x.location().page() <= l.page()).len()
        if a>0{numbering("A",a)}else{chapter(l).first()}
      }
      let ch=bucket(loc.location())
      let seq=all.slice(0,calc.min(n,all.len())).filter(x=>bucket(x.location())==ch).len()
      [#(ch)-#seq]
    }
  }
  let fs=figure.where(kind:image)
  let ts=figure.where(kind:table)
  let eq=math.equation.where(block:true)
  let fnum(n)=counter-label(fs,n)
  let tnum(n)=counter-label(ts,n)
  let ennum(n)=counter-label(eq,n)
  show heading.where(level:1):it=>{
    if it.numbering!=none{new()}
    it
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:fnum)
  show figure.where(kind:table):set figure(supplement:[表],numbering:tnum)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:image):f=>{
    let panels=kids(f.body).at(0,default:none)
    if panels==none or panels.func()!=grid{f}else{
      let uncell(z)=if z.func()==grid.cell{z.body}else{z}
      let pane(z)={
        let y=uncell(z)
        if y.func()==align{y}else if y.func()==[].func(){
          let child=y.children.find(x=>x.func()==figure and x.kind=="oni-subfigure")
          if child!=none and child.body.func()==align{child.body}else{none}
        }else{none}
      }
      let sub=pane(panels.children.first())
      if sub==none{f}else{
        let lines(z)=kids(pane(z).body)
        let panels-supported=panels.children.all(z=>pane(z)!=none and lines(z).len()>1)
        if not panels-supported{f}else{
          let legends=panels.children.map(z=>lines(z).slice(1).map(c=>if c.func()==block{c.body}else{c}).join()).join([；])
          show figure.caption.where(position:bottom):it=>[#it #block(above:3pt,align(center,legends))]
          show grid:g=>if g.children.len()==panels.children.len() and g.children.all(z=>pane(z)!=none){
            let mapped=g.children.enumerate().map(((i,z))=>{
              let item=lines(z).first()
              let content=block(width:100%,{
                set par(first-line-indent:0pt)
                align(left,text(size:10.5pt,weight:"bold",numbering("(a)",i+1)))
                align(center,item)
              })
              if uncell(z).func()==align{content}
              else{
                show figure.where(kind:"oni-subfigure"):v=>{
                  show align:a=>if a==pane(z){content}else{a}
                  v
                }
                uncell(z)
              }
            })
            grid(columns:g.columns,gutter:1em,..mapped)
          }else{g}
          f
        }
      }
    }
  }
  set math.equation(numbering:n=>[（#ennum(n)）],number-align:right)
  set footnote(numbering:"1")
  slots.body
  let ending=slots.bibliography!=none or "appendix" in slots or not blind and "acknowledgements" in slots
  if ending{new();[#metadata(none)<gxu-end>]}
  if slots.bibliography!=none{title([参考文献]);render-bib(slots.bibliography,size:12pt,leading:8pt)}
  if "appendix" in slots{
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1")
    show figure.where(kind:image):set figure(numbering:k=>numbering("A1",calc.max(1,counter(heading).get().first()),k))
    show figure.where(kind:table):set figure(numbering:k=>numbering("A1",calc.max(1,counter(heading).get().first()),k))
    set math.equation(numbering:k=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),k))])
    let rows=kids(slots.appendix)
    let has-heading=rows.any(x=>x.func()==heading and x.depth==1)
    if not has-heading{new();[#metadata(none)<gxu-app-mark>];title([附录 A]);counter(heading).update(1)}
    let first=rows.position(x=>x.func()==heading and x.depth==1)
    for (idx,x) in rows.enumerate(){
      if first!=none and idx < first{continue}
      if x.func()==heading and x.depth==1{
        new();[#metadata(none)<gxu-app-mark>]
        let prefix=if idx==first{rows.slice(0,idx)}else{()}
        if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        rehead(x,x.body,numbering:n=>[附录 #numbering("A",n)]);prefix.join()
      }else{x}
    }
  }
  if not blind and "acknowledgements" in slots{new();title([致　谢]);slots.acknowledgements}
}

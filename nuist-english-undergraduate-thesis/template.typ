#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let private(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif+zh-serif
  let sans=latin-sans+zh-sans
  let sheet=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:35mm,right:25.4mm))
  let new()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
  let cen(c,n:16pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    text([#c],font:font,size:n,weight:w)
  })
  let fields(rows,n:14pt,f:face,gap:7pt,label-width:7)={
    set text(font:f,size:n)
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    grid(columns:(label-width*n,1fr),row-gutter:gap,column-gutter:3pt,
      ..rows.map(((a,b))=>([#a：],[#b])).flatten())
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:(amount:12.7mm,all:true),leading:6pt,spacing:6pt,justify:true)
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  leaf({
    v(.6fr);cen([本科生毕业论文（设计）],n:26pt,font:sans,w:"bold")
    v(1fr);cen(if g("title_zh")==""{meta.title}else{g("title_zh")},n:18pt,font:face,w:"bold")
    v(1fr)
    fields((("学生姓名",private("author_zh")),("学　号",private("student_id")),("学　院",if blind{""}else{"语言文化学院"}),
      ("专　业","英语"),("指导教师",private("advisor"))),n:14pt)
    v(1fr);cen(g("date_zh"),n:14pt);v(.45fr)
  })
  leaf({
    v(1fr);cen(meta.title,n:16pt,w:"bold");v(1fr)
    if not blind{cen([By #names.join(", ")],n:12pt)}
    v(1fr);cen([In partial fulfillment of the requirement#linebreak()For the B. A. degree],n:12pt)
    v(1fr)
    if not blind{cen([Department of English#linebreak()College of Liberal Arts#linebreak()Nanjing University of Information Science & Technology],n:12pt)}
    v(1fr);cen(g("date_en"),n:12pt);v(.45fr)
  })
  let ch(..xs)=if g("chapter_words")==true and xs.pos().len()==1{[Chapter #numbering("I",xs.pos().first())]}else{
    if xs.pos().len()==1{numbering("1.",..xs.pos())}else{numbering("1.1",..xs.pos())}
  }
  set heading(numbering:ch)
  show heading:it=>{
    set text(font:face,weight:"bold",size:12pt)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
    block(above:12pt,below:6pt,sticky:true,it)
  }
  let sec(t,c,listed:true,centred:true)={
    new()
    if centred{show heading:it=>align(center,it);heading(t,numbering:none,outlined:listed)}
    else{heading(t,numbering:none,outlined:listed)}
    c
  }
  set page(..sheet,header:none,footer:none,numbering:none)
  if not blind and "acknowledgements" in slots{sec([Acknowledgements],slots.acknowledgements,listed:false)}
  if "abstract" in slots or "abstract-en" in slots{
    sec([ABSTRACT],{
      if not blind{
        cen(names.join(", "),n:12pt)
        cen([Department of English#linebreak()College of Liberal Arts#linebreak()Nanjing University of Information Science & Technology],n:12pt)
        v(12pt)
      }
      if "abstract-en" in slots{slots.at("abstract-en")}
      else{slots.abstract}
      if meta.keywords_en_list.len()>0 or meta.keywords_list.len()>0{
        let ks=if meta.keywords_en_list.len()>0{meta.keywords_en_list}else{meta.keywords_list}
        block({set par(first-line-indent:0pt);[#strong([Key words: ])#ks.join("; ")]})
      }
      if "abstract-en" in slots and "abstract" in slots{
        v(12pt)
        set text(lang:"zh")
        block({set par(first-line-indent:0pt);[#strong([摘　要：])#slots.abstract]})
        if meta.keywords_list.len()>0{block({set par(first-line-indent:0pt);[#strong([关键词：])#meta.keywords_list.join("；")]})}
      }
    },listed:false)
  }
  let body=nodes(slots.body)
  if body.any(root){
    sec([Contents],{
      set par(leading:3pt)
      outline(title:none,indent:2em)
    },listed:false)
    if g("catalogs")==true{
      sec([List of Figures],outline(title:none,target:figure.where(kind:image)),listed:false)
      sec([List of Tables],outline(title:none,target:figure.where(kind:table)),listed:false)
    }
  }
  new()
  set page(..sheet,header:none,footer:context cen(counter(page).display("1"),n:12pt,font:latin-serif),footer-descent:8mm,numbering:none)
  counter(page).update(1)
  show quote.where(block:true):it=>block(inset:(left:12.7mm),{
    set par(first-line-indent:0pt,leading:2pt)
    it
  })
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>context {
    let bits=if f.body.func()==table{(f.body,)}else{nodes(f.body)}
    let it=bits.first()
    let h=if it.func()==table{it.children.at(0,default:none)}else{none}
    if f.caption!=none and h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
      let n=h.children.len()
      let head-token=("nuist-table-head",f.location())
      let tail-token=("nuist-table-end",f.location())
      let hd=table.cell(colspan:n,inset:0pt,context {
        let start=query(metadata).find(x=>x.value==head-token)
        if start!=none and here().page()>start.location().page(){block(width:100%,inset:(bottom:5pt),align(left,[Continued]))}
      })
      let ft=table.cell(colspan:n,inset:0pt,context {
        let tail=query(metadata).find(x=>x.value==tail-token)
        if tail!=none and tail.location().page()>here().page(){block(width:100%,inset:(top:3pt),align(right,[Continued on the next page]))}
      })
      let rows=it.children.slice(1)
      let old-footer=rows.filter(x=>x.func()==table.footer).map(x=>x.children).flatten()
      block(width:100%,breakable:true,{
        block(sticky:true,above:0pt,below:f.gap,{metadata(head-token);f.caption})
        table(columns:(1fr,)*n,table.header(hd,table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),
          ..rows.filter(x=>x.func()!=table.footer),table.hline(stroke:.75pt),table.footer(ft,..old-footer))
        if bits.len()>1{bits.slice(1).join()}
        metadata(tail-token)
      })
    }else{f}
  }
  set table(stroke:none,align:left+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  slots.body
  if slots.bibliography!=none and slots.bibliography!=[]{
    sec(if g("style")=="modern-language-association"{[Works Cited]}else{[References]},render-bib(slots.bibliography,size:10.5pt,entry-spacing:5.25pt,leading:1pt,hanging-indent:12.7mm))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let sections=xs.any(root)
    if not sections{sec([Appendix I],slots.appendix)}
    else{
      let n=0
      let k=xs.position(root)
      let xs=if k>0{
        let pre=xs.slice(0,k)
        let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()}
        anchor+(xs.at(k),)+pre+xs.slice(k+1)
      }else{xs}
      for x in xs{
        if root(x){
          new();n+=1
          let h=heading([Appendix #numbering("I",n): #x.body],numbering:none)
          let l=x.at("label",default:none)
          if l==none{h}else{[#h#l]}
        }else{x}
      }
    }
  }
}

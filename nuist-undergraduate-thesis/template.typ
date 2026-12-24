#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let private(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif+zh-serif
  let sans=latin-sans+zh-sans
  let sheet=(paper:"a4",margin:(x:30mm,y:25mm))
  let new()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
  let cen(c,n:16pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    text([#c],font:font,size:n,weight:w)
  })
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:10.5pt * .25,spacing:10.5pt * .25,justify:true)
  set footnote(numbering:i=>[#i〕])
  set footnote.entry(indent:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let kai=zh-kai
  let ch(..xs)={
    let p=xs.pos()
    if g("social")==true{
      let k=p.at(-1,default:1)
      if p.len()==1{numbering("一、",k)}
      else if p.len()==2{numbering("（一）",k)}
      else{numbering(("1、","（1）","1.").at(p.len() - 3,default:"1."),k)}
    }else{numbering("1.1",..p)}
  }
  set heading(numbering:ch)
  show heading:it=>{
    let l=it.level
    set text(font:if l<=2{sans}else{face},size:if l==1{14pt}else{10.5pt},weight:if l<=2{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    block(above:if l==1{14.4pt}else{9pt},below:9pt,sticky:true,it)
  }
  let word(t,b,f)=block({
    set par(first-line-indent:0pt)
    [#text(t,font:sans,weight:"bold")#text(b,font:f)]
  })
  let sec(t,c,centered:false)={new();if centered{
    show heading:it=>align(center,it)
    heading(t,numbering:none)
  }else{heading(t,numbering:none)};c}
  let word(t,b,f)=block({
    set par(first-line-indent:0pt)
    [#text(t,font:if f==latin-serif{latin-serif}else{sans},weight:"bold")#text(b,font:f)]
  })
  let body=nodes(slots.body)
  set page(..sheet,header:none,footer:none,numbering:none)
  if body.any(root){
    {
      show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
        #text(it.body(),font:if it.level==1{sans}else{face},size:if it.level==1{14pt}else{10.5pt})
        #h(.3em)#box(width:1fr,it.fill)#h(.3em)#context counter(page).at(it.element.location()).first()
      ]))
      cen([目　录],n:16pt,font:sans,w:"bold");v(10.5pt);outline(title:none,depth:3,indent:2em)
    }
    new()
  }
  cen(meta.title,n:16pt,font:sans,w:"bold");v(10.5pt)
  if not blind{
    cen(names.join("、"),n:14pt)
    if private("college")!=""{cen([南京信息工程大学#private("college")，江苏 南京 210044],n:9pt)}
    v(10.5pt)
  }
  if "abstract" in slots{
    word([摘要：],slots.abstract,kai)
    if meta.keywords_list.len()>0{word([关键词：],meta.keywords_list.join("；"),kai)}
    new()
  }
  if "abstract-en" in slots{
    cen(g("title_en"),font:latin-serif,n:16pt,w:"bold");v(10.5pt)
    if not blind{
      cen(private("author_en"),n:14pt,font:latin-serif)
      if private("college_en")!=""{cen([#private("college_en"), NUIST, Nanjing 210044, China],n:9pt,font:latin-serif)}
      v(10.5pt)
    }
    word([Abstract: ],slots.at("abstract-en"),latin-serif)
    if meta.keywords_en_list.len()>0{word([Key words: ],meta.keywords_en_list.join("; "),latin-serif)}
    new()
  }
  set page(..sheet,footer:context cen(counter(page).display("1"),n:10.5pt,font:latin-serif),footer-descent:8mm,numbering:none)
  counter(page).update(1)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(inset:(bottom:5pt),align(left,text([续表#numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],size:9pt)))
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1pt),..h.children,
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let series(xs,app:false)={
    let n=0
    let chapter=g("chapter_numbers")==true
    for x in xs{
      if root(x){
        n+=1
        if app or chapter{reset()}
        if app{
          new()
          let h=heading([附录#numbering("A",n)　#x.body],numbering:none)
          let l=x.at("label",default:none)
          if l==none{h}else{[#h#l]}
        }else{x}
      }else{
        let k=calc.max(n,1)
        set heading(numbering:if app{(..seq)=>[附#numbering("A1.1",k,..seq.pos().slice(1))]}else{ch})
        set figure(numbering:if app{i=>numbering("A1",k,i)}else if chapter{i=>numbering("1-1",k,i)}else{"1"})
        set math.equation(numbering:if app{i=>[(#numbering("A1",k,i))]}else if chapter{i=>[(#numbering("1-1",k,i))]}else{"(1)"})
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    sec([参考文献],render-bib(slots.bibliography,size:9pt,entry-spacing:0pt,leading:2.25pt))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    set text(font:kai)
    show heading.where(level:1):set align(center)
    let first=xs.position(root)
    if first==none{series((heading([]),)+xs,app:true)}
    else{
      let intro=xs.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      series((xs.at(first),)+intro+xs.slice(first+1),app:true)
    }
  }
  if not blind and "acknowledgements" in slots{
    sec([致　谢],text(slots.acknowledgements,font:kai),centered:true)
  }
}

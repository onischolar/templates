#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show regex("[\\p{Latin}\\p{Nd}][\\p{Latin}\\p{Nd}\\p{M}]*"): set text(font:latin-serif)
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=("MS Mincho",)+zh-serif+latin-serif
  let sans=("MS Gothic",)+zh-sans+latin-sans
  let cn-face=(zh-serif+latin-serif).filter(f=>f not in cjk-faces.ja.serif)
  let cn-sans=(zh-sans+latin-sans).filter(f=>f not in cjk-faces.ja.sans)
  let fang=(zh-fangsong+latin-serif).filter(f=>f not in cjk-faces.ja.serif)
  let page-setup=(paper:"a4",margin:(x:20mm,y:25mm),header:none,numbering:none)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let new()=pagebreak(weak:true)
  let cen(c,n:16pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    text([#c],font:font,size:n,weight:w)
  })
  let ch(..xs)={
    let p=xs.pos()
    if g("chinese_headings")==true{numbering(("一","（一）","1.","（1）","a.").at(p.len() - 1,default:"a."),p.last())}
    else{numbering("1.1",..p)}
  }
  let endnote=counter("nuist-jp-endnote")
  let punct(c)={
    show regex("[《》〈〉，,]|[.]$"): x=>(
      ("《":"『","》":"』","〈":"「","〉":"」","，":"、",",":"、",".":"。").at(x.text,default:x.text)
    )
    c
  }
  let es=slots.bib_entries
  let note-links(c)={
    for x in nodes(c){
      if x.func()==link{(x.dest,)}
      else if x.has("body"){note-links(x.body)}
      else{()}
    }
  }
  let zh-notes=str(g("additional_zh_notes")).split("|")
  show footnote:it=>{
    endnote.step()
    context{
      let n=endnote.get().first()
      let linked=note-links(it.body)
      let china=str(n) in zh-notes or es.any(e=>e.lang.starts-with("zh") and e.target!=none and label(e.target) in linked)
      [#metadata((n:n,c:it.body,zh:china))<nuist-jp-note>]
      super(link(label("nuist-jp-note-"+str(n)),str(n)))
    }
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,lang:"ja",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:true),leading:10.5pt * .25,spacing:0pt,justify:true)
  set heading(numbering:ch)
  show heading:it=>{
    let l=it.level
    if it.body==[致谢]{cen([致　谢],n:14pt,font:cn-sans,w:"bold")}else{
    set text(font:face,weight:"bold",size:(14pt,12pt,10.5pt).at(l - 1,default:10.5pt))
    set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(inset:(left:if l==3{1em}else{0pt}),
      above:13pt,below:13pt,sticky:true,it))
    }
  }
  show quote.where(block:true):it=>block(inset:(x:1em),it)
  let ident()=if not blind{
    cen([#names.join("、")　　#g("student_id")],n:10.5pt,font:cn-face)
    cen([南京信息工程大学日语系，南京 210044],n:9pt,font:cn-face)
    v(10.5pt)
  }
  let abstract-note(title,keywords,a,ks,f)=block(inset:(x:42pt),{
    set par(first-line-indent:0pt,leading:9pt)
    [#text(title,font:if f==fang{cn-sans}else{sans},weight:"bold")#text(a,font:f,size:9pt)]
    if ks.len()>0{v(6pt);[#text(keywords,font:if f==fang{cn-sans}else{sans},weight:"bold")#text(ks.join("；"),font:f,size:9pt)]}
  })
  set page(..page-setup,footer:none)
  cen(meta.title,n:16pt,w:"bold")
  v(10.5pt);ident()
  if "abstract" in slots or "abstract-ja" in slots{
    let j=slots.at("abstract-ja",default:slots.at("abstract",default:[]))
    abstract-note([要旨：],[キーワード：],j,meta.keywords_list,face)
    new()
  }
  let body=nodes(slots.body)
  if body.any(root){
    cen([目次],n:16pt,w:"bold");v(10.5pt)
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),font:if it.element.body==[致谢]{cn-sans}else{face},size:14pt,weight:"bold")
      #h(.25em)#box(width:1fr,it.fill)#h(.25em)#it.page()
    ]))
    outline(title:none,depth:1,indent:1em);new()
  }
  set page(..page-setup,footer:context cen(counter(page).display("1"),n:10.5pt,font:latin-serif),footer-descent:8mm)
  counter(page).update(1)
  set par(leading:247mm / 30 - 10.5pt,spacing:247mm / 30 - 10.5pt)
  set text(tracking:(170mm - 46*10.5pt) / 45 - .01pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:image):set figure(supplement:[図])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let hd=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page(){pad(y:2pt,align(left,[続き]))})
        let ft=table.cell(colspan:n,inset:0pt,context {
          let tail=query(metadata).find(x=>x.value==("nuist-table-end",f.location()))
          if tail!=none and tail.location().page()>here().page(){pad(y:2pt,align(right,[次ページに続く]))}
        })
        let rows=it.children.slice(1)
        let old-footer=rows.filter(x=>x.func()==table.footer).map(x=>x.children).flatten()
        let cells=rows.filter(x=>x.func()!=table.footer)
        if cells.len()>0 {
          let last=cells.pop()
          let end=metadata(("nuist-table-end",f.location()))
          if last.func()==table.cell {
            let fields=last.fields()
            let body=fields.remove("body")
            cells.push(table.cell(..fields,[#body#end]))
          } else {cells.push([#last#end])}
        }
        table(columns:(1fr,)*n,table.header(hd,table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),
          ..cells,table.hline(stroke:.75pt),table.footer(ft,..old-footer))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:left+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote.entry(separator:none)
  show footnote.entry:_=>[]
  slots.body
  if "appendix" in slots{
    new();heading([付録],numbering:none)
    slots.appendix
  }
  context{
    let notes=query(<nuist-jp-note>)
    if notes.len()>0{
      v(26pt)
      show heading:it=>align(left,text(it,font:sans,size:10.5pt,weight:"bold"))
      heading([注],numbering:none,outlined:false)
      set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
      show footnote:it=>it.body
      for x in notes{
        let e=x.value
        let dest=label("nuist-jp-note-"+str(e.n))
        [#par(text([#e.n　#punct(e.c)],font:if e.zh{fang}else{face},size:10.5pt))#dest]
      }
    }
  }
  if slots.bibliography not in (none,[]){
    v(26pt)
    show heading:it=>align(left,text(it,font:sans,size:10.5pt,weight:"bold"))
    heading([参考文献],numbering:none,outlined:false)
    set par(first-line-indent:0pt,leading:10.5pt * .25,spacing:8pt)
    slots.at("bib_manual",default:none)
    let manual=g("reference_sort").split(regex("[| 　]+")).filter(k=>k!="")
    let jp(e)=e.lang == "ja"
    let jp-rows=es.filter(jp)
    let listed=jp-rows.filter(e=>e.key in manual).sorted(key:e=>manual.enumerate().find(p=>p.last()==e.key).first())
    let unlisted=jp-rows.filter(e=>e.key not in manual).sorted(key:e=>lower(e.key))
    let others=es.filter(e=>not jp(e)).sorted(key:e=>e.at("order",default:e.index))
    let rows=if es.any(e=>e.label!=none){es}else{others.filter(e=>e.lang.starts-with("zh"))+listed+unlisted+others.filter(e=>not e.lang.starts-with("zh"))}
    let i=0
    for e in rows{
        i+=1
        let row=par([#if e.label!=none{e.label}else{[#sym.bracket.l#i#sym.bracket.r]} #text(punct(e.body),font:if e.lang.starts-with("zh") and not jp(e){fang}else{face},size:10.5pt)])
        if e.target==none{row}else{[#row#label(e.target)]}
    }
  }
  if "abstract-zh" in slots{
    new();set text(lang:"zh")
    cen(g("title_zh"),n:16pt,font:cn-face,w:"bold");v(10.5pt);ident()
    abstract-note([摘要：],[关键词：],slots.at("abstract-zh"),meta.keywords_en_list,fang)
  }
  if not blind and "acknowledgements" in slots{
    new();heading([致谢],numbering:none);v(10.5pt);text(font:cn-face,lang:"zh",slots.acknowledgements)
  }
}

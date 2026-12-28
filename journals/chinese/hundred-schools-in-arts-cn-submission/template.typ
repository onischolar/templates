#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],())
  let units=records.map(x=>x.name).filter(has).dedup()
  let sz=10.5pt
  let pitch=16pt
  let lead=pitch - sz
  set document(title:meta.title,author:authors.map(a=>a.name))
  let frame=(width:210mm,height:285mm,margin:(x:18mm,top:22mm,bottom:18mm),
    numbering:"1",number-align:right+bottom,footer-descent:12pt)
  set page(..frame,columns:2)
  set columns(gutter:21pt)
  set text(font:zh-serif,size:sz,lang:"zh",top-edge:sz,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,size:sz,p:pitch,font:zh-serif,weight:"regular",pos:left,
      above:0pt,below:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      let ld=calc.max(2pt,p - size)
      set par(first-line-indent:0pt,leading:ld,spacing:ld,justify:pos==left)
      align(pos,c)
    })
  }
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let name=if en{a.name_en}else{a.name}
    let ids=a.affiliation_list.map(u=>units.position(n=>n==u.name)).filter(i=>i!=none).dedup()
    [#name#if units.len()>1 and ids.len()>0{super(ids.map(i=>str(i+1)).join(","))}]
  }).join(if en{[, ]}else{[，]})
  let addresses(en:false)=units.enumerate().map(((i,n))=>{
    let rec=records.find(r=>r.name==n and has(r.at("name_en",default:"")))
    let value=if en{if rec!=none{rec.name_en}else{""}}else{n}
    if has(value){[#if units.len()>1{[#(i+1). ]}#value]}
  }).filter(has).join(if en{[; ]}else{[；]})
  let contact=if has(g("corresponding_author")){g("corresponding_author")}else{
    authors.filter(a=>a.at("corresponding",default:false) or a.at("is_corresponding",default:false))
      .map(a=>if has(a.at("email",default:"")){a.name+"，"+a.email}else{a.name}).join("；")
  }
  let notes=if named{(
    if has(g("funding")){[基金项目：#g("funding")]}else{[]},
    if has(g("author_bio")){[作者简介：#g("author_bio")]}else{[]},

  ).filter(has)}else{()}
  set footnote(numbering:n=>numbering("①",n))
  set footnote.entry(separator:none,indent:0pt,clearance:10pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:e=>if notes.len()>0 and e.note.body==notes.join(linebreak()){
    line(length:50%,stroke:.45pt)
    e
  }
  let front=block(width:100%,{
    if has(g("manuscript_number")){row([原稿编号：#g("manuscript_number")],size:9pt,pos:right)}
    if has(g("article_number")){row([文章编号：#g("article_number")],size:9pt,pos:left)}
    row([#meta.title#if named and has(g("funding")){super[\*]}],size:24pt,p:31pt,font:zh-strong,weight:"bold",
      pos:center,above:10pt,below:14pt,sticky:true)
    if has(g("subtitle")){
      row([——#g("subtitle")],font:zh-serif,size:13.7pt,p:19pt,pos:center,below:8pt)
    }
    if authors.len()>0{
      row(names(),font:zh-strong,size:12pt,p:19pt,pos:center,below:6pt)
      if has(addresses()){row([（#addresses()）],size:9.5pt,p:15pt,pos:center,below:12pt)}
    }
    block(width:100%,inset:(x:37pt),{
      if has(s("abstract")){row([#strong[摘　要：]#s("abstract")],size:10.5pt,p:16pt)}
      if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],size:10.5pt,p:16pt)}
      if has(g("classification")) or has(g("document_code")){
        row([#if has(g("classification")){[中图分类号：#g("classification")　]}
          #if has(g("document_code")){[文献标识码：#g("document_code")　]}
          ],size:9.5pt,p:15pt)
      }
    })
  })
  context{
    if measure(front,width:493.2pt).height>600pt {set page(..frame,columns:1);front}
    else {place(top,scope:"parent",float:true,clearance:10pt,front)}
  }
  if notes.len()>0{
    footnote(numbering:_=>[],notes.join(linebreak()))
    counter(footnote).update(0)
  }
  let circ(i)=if i<=50{numbering("①",i)}else{
    box(stroke:.4pt,radius:50%,inset:.8pt,text(size:.65em,str(i)))
  }
  let note-anchor(i)=label("hsa-endnote-"+str(i))
  let end-c=counter("hsa-notes")
  let note-show(n)={
    end-c.step()
    context{
      let i=end-c.get().first()
      [#metadata((i,n.body)) <hsa-note>#super(link(note-anchor(i),circ(i)))]
    }
  }
  let hnum(..ns)={
    let a=ns.pos()
    if a.len()==1 {[#numbering("一",a.first())、]}
    else if a.len()==2 {[（#numbering("一",a.last())）]}
    else if a.len()==3 {[#a.last(). ]}
    else {[(#a.last()) ]}
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-strong,size:10.3pt,weight:"bold")
  show heading.where(level:1):set text(size:11.8pt)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:8.8pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:sz)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  // All body notes belong to the endnote section; native wide-figure note recovery must not also print them under a figure.
  show: oni-figures.with(layout:p=>{
    if p.above {p.caption; p.body} else {p.body; p.caption}
    if p.translated!=none {block(above:.35em,p.translated)}
    if p.note!=none {block(above:.35em,align(left,text(size:.85em,p.note)))}
  })
  {
    show footnote:n=>note-show(n)
    if has(s("body")){s("body")}
    let render-appendix(doc) = {
      counter(heading).update(0)
      set heading(supplement: [附录], numbering: (..args) => {
        let ns = args.pos()
        if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
        else { numbering("A.1", ..ns) }
      })
      let nodes = doc.fields().at("children", default: (doc,))
      let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
      let part(content, letter) = {
        for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
        counter(math.equation).update(0)
        let num(n) = letter + str(n)
        show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
        set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
        content
      }
      if cuts.len() == 0 {
        heading(numbering: none)[附录 A]
        counter(heading).update((1,))
        part(doc, "A")
      } else {
        for (i, start) in cuts.enumerate() {
          let stop = cuts.at(i + 1, default: nodes.len())
          nodes.at(start)
          let prefix = if i == 0 { nodes.slice(0, start) } else { () }
          part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
        }
      }
    }
    if has(s("appendix")){ render-appendix(s("appendix")) }
    if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],above:5pt)}
  }
  context{
    let ns=query(<hsa-note>).sorted(key:n=>n.value.first())
    if ns.len()>0{
      block(sticky:true,above:8pt,below:5pt,text(font:zh-strong,size:10.5pt,weight:"bold")[注释：])
      set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:1.3em,leading:6pt,spacing:6pt,justify:true)
      for n in ns{
        let (i,b)=n.value
        par([#metadata(none)#note-anchor(i)#link(n.location(),circ(i))#h(.35em)#b])
      }
    }
  }
  if has(s("bibliography")){
    block(sticky:true,above:8pt,below:5pt,text(font:zh-strong,size:10.5pt,weight:"bold")[参考文献：])
    let entries=slots.at("bib_entries",default:())
    let corrections=g("reference_text").split("\n").map(l=>l.split("｜"))
      .filter(x=>x.len()==2 and has(x.last()))
    if corrections.len()>0 and entries.len()>0{
      let revised=entries.map(e=>{
        let c=corrections.find(x=>x.first()==e.key)
        if c!=none{
          e.insert("body",if e.label==none{[#text("["+str(e.index)+"] ")#text(c.last())]}
            else{text(c.last())})
        }
        e
      })
      render-bib(s("bib_manual"),size:8.8pt,leading:5.4pt)
      set text(size:8.8pt)
      oni-bib-default(mode:"hanging",entries:revised,leading:5.4pt)
    }else{render-bib(s("bibliography"),size:8.8pt,leading:5.4pt,hanging-indent:15pt)}
  }
  let contact-row=if named and (has(contact) or has(g("contact_details"))){
    row([#if has(contact){[通讯作者：#contact　]}
      #if has(g("contact_details")){[联系方式：#g("contact_details")]}],size:9pt,above:8pt)
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    let tail=block(width:100%,{
      if has(g("title_en")){
        row(g("title_en"),font:latin-serif,size:13.5pt,p:20pt,pos:center,
          weight:"bold",above:10pt,below:5pt,sticky:true)
      }
      if has(g("subtitle_en")){
        row([—#g("subtitle_en")],font:latin-serif,size:10.3pt,p:15pt,pos:center,below:5pt)
      }
      if authors.len()>0 and has(names(en:true)){
        row(names(en:true),font:latin-serif,size:10.3pt,p:16pt,pos:center,below:4pt)
      }
      if has(addresses(en:true)){
        row([( #addresses(en:true) )],font:latin-serif,size:8.8pt,p:14.2pt,pos:center,below:6pt)
      }
      block(width:100%,inset:(x:28pt),{
        if has(s("abstract-en")){
          row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:9.5pt,p:15pt,above:5pt)
        }
        if meta.keywords_en_list.len()>0{
          row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:9.5pt,p:15pt)
        }
      })
    })
    pagebreak(weak:true)
    set page(..frame,columns:1)
    tail
    contact-row
  }else{contact-row}
}

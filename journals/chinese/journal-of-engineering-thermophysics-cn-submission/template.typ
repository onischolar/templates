#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-caption-en-above
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],())
  let units=records.map(x=>x.name).filter(has).dedup()
  let sz=10.5pt
  let pitch=15.6pt
  let lead=pitch - sz
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:51.05pt,y:70.9pt),columns:2)
  set columns(gutter:21.25pt)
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
    if has(value){[#if units.len()>1{super(str(i+1))}#value]}
  }).filter(has).join(if en{[; ]}else{[；]})
  let contact=if has(g("corresponding_author")){g("corresponding_author")}else{
    authors.filter(a=>a.at("corresponding",default:false) or a.at("is_corresponding",default:false))
      .map(a=>if has(a.at("email",default:"")){a.name+"，"+a.email}else{a.name}).join("；")
  }
  let notes=if named{(
    if has(g("funding")){[基金项目：#g("funding")]}else{[]},
    if has(g("author_bio")){[作者简介：#g("author_bio")]}else{[]},
    if has(contact){[通信作者：#contact]}else{[]},
  ).filter(has)}else{()}
  set footnote(numbering:"1")
  set footnote.entry(indent:0pt,clearance:10pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let front=block(width:100%,{
    if has(g("subject")){row(g("subject"),pos:right,size:9pt)}
    if has(g("manuscript_number")){
      row([编号：#g("manuscript_number")],size:9pt,pos:right,below:5pt)
    }
    row(meta.title,size:22pt,p:31pt,font:zh-strong,weight:"bold",
      pos:center,above:7.8pt,below:7.8pt,sticky:true)
    if authors.len()>0{
      row(names(),size:12pt,p:15.6pt,pos:center,below:7.8pt)
      if has(addresses()){row([（#addresses()）],size:9pt,pos:center)}
    }
    block(width:100%,inset:(x:22pt),{
      if has(s("abstract")){row([#strong[摘  要  ]#s("abstract")],size:9pt,above:7.8pt)}
      if meta.keywords_list.len()>0{
        row([#strong[关键词  ]#meta.keywords_list.join("；")],size:9pt)
      }
      if has(g("classification")) or has(g("document_code")) or has(g("article_number")){
        row([#if has(g("classification")){[中图分类号：#g("classification")　]}
          #if has(g("document_code")){[文献标识码：#g("document_code")　]}
          #if has(g("article_number")){[文章编号：#g("article_number")]}],size:9pt)
      }
      if has(g("title_en")){
        row(g("title_en"),font:latin-serif,size:14pt,p:21pt,pos:center,
          weight:"bold",above:7.8pt,below:5pt,sticky:true)
      }
      if authors.len()>0 and has(names(en:true)){
        row(names(en:true),font:latin-serif,size:10.5pt,p:15.6pt,pos:center,below:4pt)
      }
      if has(addresses(en:true)){
        row([( #addresses(en:true) )],font:latin-serif,size:9pt,pos:center,below:5pt)
      }
      if has(s("abstract-en")){
        row([#strong[Abstract  ]#s("abstract-en")],font:latin-serif,size:10.5pt,above:7.8pt)
      }
      if meta.keywords_en_list.len()>0{
        row([#strong[Key words  ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)
      }
    })
  })
  context {
    if measure(front,width:493.2pt).height>600pt {
      set page(paper:"a4",margin:(x:51.05pt,y:70.9pt),columns:1)
      front
    }else{
      place(top,scope:"parent",float:true,clearance:8pt,front)
    }
  }
  if notes.len()>0{
    footnote(numbering:_=>[],notes.join(linebreak()))
    counter(footnote).update(0)
  }
  set heading(numbering:"1.1")
  show heading.where(level:1):h=>context{
    let first=query(heading.where(level:1)).first(default:none)
    if h.body==[引言] and first!=none and h.location()==first.location(){
      counter(heading).update(0)
      heading(level:1,numbering:none,outlined:false)[0 #h.body]
    }else{h}
  }
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:7pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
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
  if named and has(s("acknowledgements")){heading(numbering:none)[致  谢];s("acknowledgements")}
  if has(s("bibliography")){
    block(sticky:true,above:8pt,below:5pt,text(font:zh-strong,size:10.5pt,weight:"bold")[参考文献])
    let entries=slots.at("bib_entries",default:())
    let translations=g("reference_translation").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    let corrections=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    if (corrections.len()>0 or translations.len()>0) and entries.len()>0{
      let revised=entries.map(e=>{
        let c=corrections.find(x=>x.first()==e.key)
        let tr=translations.find(x=>x.first()==e.key)
        if c!=none{e.insert("body",if e.label==none{[#text("["+str(e.index)+"] ")#text(c.last())]}else{text(c.last())})}
        if e.lang=="zh" and tr!=none{e.insert("body",[#e.body#linebreak()#text(tr.last(),font:latin-serif)])}
        e
      })
      render-bib(s("bib_manual"),size:9pt,leading:6.6pt)
      set text(size:9pt)
      oni-bib-default(mode:"hanging",entries:revised,leading:6.6pt)
    }else{render-bib(s("bibliography"),size:9pt,leading:6.6pt,hanging-indent:24pt)}
  }
  if named and has(g("submission_contact")){
    pagebreak()
    set page(paper:"a4",margin:(x:51.05pt,y:70.9pt),columns:1)
    heading(numbering:none)[投稿联系人]
    row(g("submission_contact"))
  }
}

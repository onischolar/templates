#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=meta.authors
  let allunits=authors.map(a=>a.affiliation_list).flatten()
  let names=allunits.map(u=>u.name).filter(n=>n!="").dedup()
  let unit-list(a,en:false)=a.affiliation_list.map(u=>if en {u.at("name_en",default:"")}else{u.name}).filter(x=>x!="").dedup()
  let plain(c)=block(width:100%,{set par(first-line-indent:0pt,justify:false);c})
  set document(title:meta.title,author:if named{authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:(x:63pt,top:82pt,bottom:64pt),numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6.1pt,spacing:6.1pt)
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  let num(..values)={
    let ns=values.pos()
    let n=ns.last()
    if ns.len()==1{numbering("一",n)+"、"}
    else if ns.len()==2{"（"+numbering("一",n)+"）"}
    else if ns.len()==3{str(n)+"."}
    else if ns.len()==4{"（"+str(n)+"）"}
    else{circ(n)}
  }
  set heading(numbering:num)
  show heading:it=>block(width:100%,above:16.2pt,below:16.2pt,sticky:true,{
    set par(first-line-indent:0pt,leading:7.5pt,justify:false)
    let n=if it.numbering==none{[]}else{context [#counter(heading).display(it.numbering)#h(.35em)]}
    align(left,text(font:zh-serif,size:if it.level==1{12pt}else{10.5pt},weight:if it.level==1{"bold"}else{"regular"},[#n#it.body]))
  })
  let end-counter=counter("ethics-endnotes")
  let anchor(n)=label("ethics-note-"+str(n))
  let note-mark(f)={
    end-counter.step()
    context{
      let n=end-counter.get().first()
      super(link(anchor(n),circ(n)))
      [#metadata((n:n,body:f.body)) <ethics-endnote>]
    }
  }
  set footnote.entry(separator:none,gap:0pt,clearance:0pt,indent:0pt)
  show footnote.entry:_=>[]
  let has-note(c)={
    if c.func()==footnote{true}
    else if c.func()==[].func(){c.children.any(has-note)}
    else if c.func() in (list,enum){c.children.any(has-note)}
    else if c.func() in (quote,strong,emph,link,list.item,enum.item,par){has-note(c.body)}
    else{false}
  }
  let render-endnotes(c)={
    if c.func()==footnote{note-mark(c)}
    else if c.func()==[].func(){c.children.map(render-endnotes).join()}
    else if not has-note(c){c}
    else if c.func()==quote{quote(block:c.block,render-endnotes(c.body))}
    else if c.func()==par{par(render-endnotes(c.body))}
    else if c.func()==strong{strong(render-endnotes(c.body))}
    else if c.func()==emph{emph(render-endnotes(c.body))}
    else if c.func()==link{link(c.dest,render-endnotes(c.body))}
    else if c.func()==list.item{list.item(render-endnotes(c.body))}
    else if c.func()==enum.item{if c.fields().at("number",default:none)==none{enum.item(render-endnotes(c.body))}else{enum.item(c.number,render-endnotes(c.body))}}
    else if c.func()==list{list(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else if c.func()==enum{enum(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else{c}
  }
  show footnote:f=>note-mark(f)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-sans,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  set table(stroke:none,inset:(x:4pt,y:3pt),align:left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4.3pt,spacing:4.3pt)
  show table.cell:c=>if has-note(c.body){render-endnotes(c.body)}else{c}
  let people=authors.map(a=>a.name+if unit-list(a).len()>0{"，"+unit-list(a).join("、")}else{""}).join("；")
  if named and (authors.len()>0 or (get("funding"),get("author_bio"),get("contact")).any(ok)){
    block(width:100%,below:28pt,align(center,plain(text(font:zh-serif,size:20pt,weight:"bold",meta.title))))
    block(width:100%,{
      set par(first-line-indent:0pt,leading:8pt,spacing:15pt)
      if ok(people){[作者及单位：#people];parbreak()}
      if ok(get("author_bio")){[作者简介：#get("author_bio")];parbreak()}
      if ok(get("funding")){[基金项目：#get("funding")];parbreak()}
      if ok(get("contact")){[联系信息：#get("contact")];parbreak()}
      for a in authors{if ok(a.at("email",default:none)){[#a.name #a.email];parbreak()}}
    })
    pagebreak()
  }
  block(width:100%,below:20pt,sticky:true,
    align(center,plain(text(font:zh-serif,size:20pt,weight:"bold",meta.title))))
  if "abstract" in slots or meta.keywords_list.len()>0{
    block(width:100%,inset:(x:21pt),above:8pt,below:12pt,{
      set text(font:zh-fangsong,size:9pt)
      set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt,justify:true)
      if "abstract" in slots{[#text(font:zh-strong)[［摘　要］]#slots.abstract];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-strong)[［关键词］]#meta.keywords_list.join("；")]}
    })
  }
  render-endnotes(slots.body)
  if "appendix" in slots{
    let app-label = [附录]
    let app = slots.appendix
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    render-endnotes(app)
  }
  if named and "acknowledgements" in slots{heading(numbering:none)[致谢];render-endnotes(slots.acknowledgements)}
  context{
    let notes=query(<ethics-endnote>)
    if notes.len()>0{
      block(width:100%,sticky:true,above:12pt,below:6pt,text(font:zh-strong,size:10.5pt)[［注释］])
      set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:4pt,spacing:4pt)
      for e in notes{
        let n=e.value.n
        [#metadata(none)#anchor(n)#link(e.location(),circ(n)) #h(.35em)#e.value.body]
        parbreak()
      }
    }
  }
  let bib=slots.at("bibliography",default:none)
  if ok(bib){
    block(width:100%,sticky:true,above:12pt,below:6pt,text(font:zh-strong,size:10.5pt)[［参考文献］])
    let manual=slots.at("bib_manual",default:none)
    if ok(manual){render-bib(manual,size:9pt,leading:4.5pt)}
    let overrides=get("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
    let entries=slots.bib_entries.map(e=>{
      let o=overrides.find(x=>x.first()==e.key)
      if o!=none{
        e.insert("body",text(o.last()))
        if e.label==none{e.insert("label",[\[#e.index\]])}
      }
      e
    })
    set text(font:zh-serif,size:9pt)
    oni-bib-default(entries:entries,leading:4.5pt)
  }
  if get("title_en")!="" or "abstract-en" in slots or meta.keywords_en_list.len()>0{
    v(6pt)
    set text(font:latin-serif,size:9.7pt,lang:"en")
    block(width:100%,sticky:true,{
      if get("title_en")!=""{align(center,plain(text(size:14pt,weight:"bold",get("title_en"))))}
    })
    if "abstract-en" in slots{block(sticky:meta.keywords_en_list.len()>0,plain([#strong[Abstract]#h(1em)#slots.at("abstract-en")]))}
    if meta.keywords_en_list.len()>0{plain([#strong[Key words]#h(1em)#meta.keywords_en_list.join("; ")])}
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let cn=latin-serif+zh-serif
  let sans=zh-strong
  let fang=zh-fangsong
  let get(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let records=meta.at("affiliations",default:())
  let named=records.filter(r=>not repr(r).starts-with("\""))
  let known=records.map(r=>if repr(r).starts-with("\""){r}else{r.name})
  let units-of(s)={
    if s==""{()}else if s in known{(s,)}else{
      let prefix=known.sorted(key:u=>0-u.len()).find(u=>s.starts-with(u+", "))
      if prefix==none{s.split(regex("[；;\\n]\\s*")).filter(u=>u!="")}else{(prefix,)+units-of(s.slice(prefix.len()+2))}
    }
  }
  let belongs(a)=units-of(a.at("affiliation",default:"")).dedup()
  let units=authors.map(belongs).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false)==true)
  let name-key(en)=if en{"name_en"}else{"name"}
  let n-stars(a)=if a in contacts{(("*",)*(contacts.position(b=>a==b)+1)).join()}else{""}
  let field(body,size:10.5pt,font:cn,weight:"regular",side:left,leading:4pt,sticky:false)=block(width:100%,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt,overhang:false)
    set align(side);set par(first-line-indent:0pt,spacing:leading,leading:leading,justify:false)
    body
  })
  let centered(body,size:10.5pt,font:cn,weight:"regular",sticky:false)=field(body,size:size,font:font,weight:weight,side:center,sticky:sticky)
  let authors-and-units(en:false)={
    let visible=authors.filter(a=>a.at(name-key(en),default:"")!="")
    if visible.len()>0{
      centered(visible.map(a=>{
        let ids=if units.len()>1{belongs(a).map(u=>str(units.position(t=>t==u)+1)).join(",")}else{""}
        let m=ids+n-stars(a)
        [#a.at(name-key(en))#if m!=""{super(m)}]
      }).join(if en{[, ]}else{[，]}),size:if en{10.5pt}else{12pt},font:if en{latin-serif}else{fang},sticky:true)
      v(4pt)
      for (i,u) in units.enumerate(){
        let reg=named.find(r=>r.name==u and r.at("name_en",default:"")!="")
        let alt=visible.find(a=>belongs(a)==(u,) and a.at("affiliation_en",default:"")!="")
        let line=if not en{u}else if reg!=none{reg.name_en}else if alt!=none{alt.affiliation_en}else{""}
        if line!=""{centered([#if units.len()>1{[#(i+1).#h(.25em)]}#line],size:9pt,font:if en{latin-serif}else{fang})}
      }
    }
  }
  let abstract(en:false)={
    let key=if en{"abstract-en"}else{"abstract"}
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    block(inset:(x:21pt),width:100%,{
      set text(font:if en{latin-serif}else{cn},size:9pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt,justify:true)
      if key in slots{
        [#(if en{"Abstract: "}else{"摘  要："})#slots.at(key)]
        parbreak()
      }
      if kw.len()>0{[#(if en{"Key words: "}else{"关键词："})#kw.join(if en{"; "}else{"；"})];parbreak()}
      if not en{
        for (k,label) in (("clc","中图分类号："),("doc_code","文献标识码："),("doi","DOI: ")){
          if get(k)!=""{[#label#get(k)#h(1em)]}
        }
      }
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,top:37mm,bottom:30mm))
  set text(font:cn,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  show regex("[!-~]{56,}"):it=>it.text.clusters().chunks(10).map(x=>x.join("")).join(sym.zws)
  centered(meta.title,size:22pt,font:sans,weight:"bold",sticky:true)
  if authors.len()>0{v(15.6pt);authors-and-units()}
  v(15.6pt);abstract()
  if get("title_en")!="" or "abstract-en" in slots or meta.keywords_en_list.len()>0{
    v(15.6pt)
    if get("title_en")!=""{centered(meta.title_en,size:14pt,font:latin-serif,weight:"bold",sticky:true)}
    if authors.len()>0{v(15.6pt);authors-and-units(en:true)}
    v(15.6pt);abstract(en:true)
  }
  v(15.6pt)
  set heading(numbering:"1.1")
  show heading:set text(font:sans,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:5.1pt,below:5.1pt)
  show heading.where(level:1):set block(above:12.9pt,below:12.9pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(size:9pt)
    show figure.caption:set align(center)
    show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
    show figure.caption.where(position:top):set block(sticky:true)
    show figure.where(kind:image):set figure(supplement:[图])
    show figure.where(kind:table):set figure(supplement:[表])
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption.where(position:top):set text(font:sans,weight:"bold")
    show figure.where(kind:image):f=>block(above:8pt,below:8pt,f)
    show figure.where(kind:image):f=>{
      show block.where(above:.35em):b=>if f.caption!=none and b.body.func()!=align{
        let t=b.body.at("children",default:(b.body,)).first().at("text",default:"")
        if t.starts-with("("){b}else{context centered([Fig.#f.caption.counter.display(f.numbering) #b.body],size:9pt,font:latin-serif)}
      }else{b}
      f
    }
    show figure.where(kind:table):f=>context{
      let c=f.body.at("children",default:())
      let n=if f.caption!=none and f.numbering!=none{f.caption.counter.display(f.numbering)}else{[]}
      show table:t=>{
        let h=t.children.at(0,default:none)
        if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
          let count=h.children.len()
          let cont=table.cell(colspan:count,inset:0pt,context if here().page()>f.location().page(){centered([续表 #n],size:9pt);v(5pt)})
          block(breakable:t.children.len()>count*8,table(columns:(1fr,)*count,align:t.align,
            table.header(cont,table.hline(stroke:.8pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.8pt)))
        }else{t}
      }
      block(breakable:true,above:7pt,below:7pt,if f.caption!=none and c.len()==2 and c.first().func()==table{
        f.caption
        {show align:_=>[];show block.where(above:.35em):b=>if b.body.func()!=align{
          block(sticky:true,width:100%,above:2pt,{set align(center);text(font:latin-serif,size:9pt)[Tab.#n #b.body]})
        };c.last()}
        v(3pt);c.first()
        {show block:b=>if b.body.func()==align{b};c.last()}
      }else{f})
    }
    set table(stroke:none,inset:(x:3pt,y:3pt))
    show table:set text(size:9pt)
    show table:set par(first-line-indent:0pt,leading:3pt)
    show figure.where(kind:"theorem"):f=>{show "Theorem":[定理];f}
    show figure.where(kind:"lemma"):f=>{show "Lemma":[引理];f}
    show figure.where(kind:"definition"):f=>{show "Definition":[定义];f}
    show figure.where(kind:"axiom"):f=>{show "Axiom":[公理];f}
    show figure.where(kind:"proposition"):f=>{show "Proposition":[命题];f}
    show figure.where(kind:"corollary"):f=>{show "Corollary":[推论];f}
    show figure.where(kind:"proof"):f=>{
      show strong:s=>{
        let first=s.body.at("children",default:(s.body,)).first()
        if first.at("text",default:"")=="Proof"{strong[证明]}else{s}
      }
      show "□": [证毕]
      f
    }
    slots.body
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
    if "appendix" in slots{ render-appendix(slots.appendix) }
    if not blind and "acknowledgements" in slots{
      field([致谢],size:9pt,font:sans,weight:"bold",sticky:true);slots.acknowledgements
    }
    if slots.bibliography!=none{
      v(7.8pt);field([参考文献],size:9pt,font:sans,weight:"bold",sticky:true)
      show block:b=>if b.body!=[]{[#linebreak()#b.body]}
      render-bib(slots.bibliography,size:9pt,leading:6.6pt,entry-spacing:0pt)
    }
    if not blind and "biography" in slots{
      v(15.6pt);field([作者简介],size:9pt,font:sans,weight:"bold",sticky:true)
      show image: set align(center)
      set text(size:9pt)
      slots.biography
    }
}

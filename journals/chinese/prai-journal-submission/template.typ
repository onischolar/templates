#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let get(k) = meta.at(k, default: "")
  let authorval(a, k) = a.at(k, default: "")
  let units(a)=a.at("affiliation_list",default:())
  let institutions=authors.map(a=>units(a).map(u=>u.name)).flatten().dedup()
  let affiliation(a)=units(a).map(u=>institutions.position(x=>x==u.name)).filter(i=>i!=none).map(i=>str(i+1)).join(",")
  let people(en: false) = {
    let namekey=if en {"name_en"} else {"name"}
    let affkey=if en {"affiliation_en"} else {"affiliation"}
    let parts=authors.filter(a=>authorval(a,namekey)!="")
    if parts.len()>0 {
      align(center,text(size:12pt,parts.map(a => {
        let n=affiliation(a)
        let name=a.at(namekey)
        let author=[#name#super(if n!="" and institutions.len()>1 {n})]
        if name.clusters().len()<=32 {box(author)} else {author}
      }).join(if en {", "} else {"，"})))
      let addresses=institutions.enumerate().map(((i,inst))=>{
        let u=authors.map(a=>units(a)).flatten().find(u=>u.name==inst)
        let n=if en{let v=u.at("name_en",default:"");if v in (none,""){inst}else{v}}else{inst}
        [#(i+1). #n]
      }).filter(x=>x!=none)
      if addresses.len()>0 {align(center,text(size:9pt,[(#addresses.join(if en {"; "} else {"；"}))]))}
    }
  }
  let field(label,value) = block(above:3pt,below:3pt)[#strong(label)#value]
  let noindent(body) = {set par(first-line-indent:0pt);body}
  let abstract(style, value) = if value != none {
    block(above:5pt,below:3pt,breakable:true,noindent([#strong(style)#value]))
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:22mm,y:23mm),numbering:"1",number-align:right)
  set text(font:zh-serif,lang:"zh",size:10.5pt)
  set par(justify:true,first-line-indent:2em,leading:4pt,spacing:4pt)
  set heading(numbering:"1.1.1")
  show heading: set par(first-line-indent:0pt)
  show heading: set block(sticky:true,above:10pt,below:4pt)
  show heading: set text(font:zh-sans,size:11pt,weight:"bold")
  show heading.where(level:1): set text(size:12pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size:10.5pt)
  set math.equation(numbering:n=>[（#n）],supplement:[式],number-align:end)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:image): f=>{
    show figure.caption.where(position:bottom): c=>{
      show block.where(above:.35em): b=>if b.body.func()!=align {
        context text(size:9pt,lang:"en")[#if c.numbering!=none {[Fig.#c.counter.display(c.numbering) ]}#b.body];parbreak()
      }else{b}
      c
    }
    f
  }
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:table): set block(breakable:true)
  show figure.where(kind:table): f=>{
    let parts=if f.body.func()==[].func(){f.body.children}else{()}
    if f.caption!=none and parts.len()==2 and parts.first().func()==table {
      let n=context f.caption.counter.display(f.caption.numbering)
      block(width:100%,breakable:true,{
        block(sticky:true,above:0pt,below:f.gap,f.caption)
        // The standard figure contributes its translation and note separately.
        {show align: _=>[];show block: it=>if it.body.func()!=align {
          v(2pt);text(size:9pt,lang:"en")[Table #n #it.body];parbreak();v(2pt)
        };parts.last()}
        {show block:set block(breakable:true);parts.first()}
        {show block: it=>if it.body.func()==align {it};parts.last()}
      })
    }else{block(width:100%,breakable:true,{if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)};show block:set block(breakable:true);f.body})}
  }
  show figure.caption: set text(size:9pt,weight:"bold")
  show figure.caption: set par(first-line-indent:0pt,justify:false)
  set figure.caption(separator:h(.6em))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt)
  show table: set text(size:9pt)
  show figure.where(kind:"algorithm"): set figure(supplement:[算法])
  show figure.where(kind:"algorithm"): x => {
    show regex("^Algorithm"): [算法]
    x
  }
  align(center,block(below:9pt,sticky:true,text(size:18pt,font:zh-sans,weight:"bold",meta.title)))
  people()
  noindent({
    abstract([摘　要：],slots.at("abstract",default:none))
    if meta.keywords_list.len()>0 {field([关键词：],meta.keywords_list.join("；"))}
    let en=get("title_en")
    if en!="" {
      align(center,block(above:9pt,below:6pt,sticky:true,text(lang:"en",font:latin-serif,size:14pt,weight:"bold",en)))
    }else if authors.any(a=>a.at("name_en",default:"")!=""){v(4pt)}
    people(en:true)
    if "abstract-en" in slots {set text(lang:"en");abstract([Abstract: ],slots.at("abstract-en"))}
    if meta.keywords_en_list.len()>0 {set text(lang:"en");field([Key words: ],meta.keywords_en_list.join("; "))}
  })
  slots.body
  if "acknowledgements" in slots and named {heading(numbering:none)[致谢];slots.acknowledgements}
  if "appendix" in slots {
    heading(numbering:none)[附录]
    counter(heading).update(0);set heading(numbering:"A.1")
    slots.appendix
  }
  if slots.bibliography != none {
    heading(numbering:none)[参考文献]
    show block: it => [#linebreak()#it.body]
    render-bib(slots.bibliography,size:9pt,leading:4pt,entry-spacing:5pt)
  }
  let bios=authors.filter(a=>authorval(a,"biography")!="" or authorval(a,"biography_en")!="")
  if bios.len()>0 {
    heading(numbering:none)[作者简介]
    noindent(for a in bios {
      block(above:5pt,below:2pt,breakable:true,text(size:9pt,{
        [#strong(a.name) #authorval(a,"biography")]
        if authorval(a,"name_en")!="" and authorval(a,"biography_en")!="" {
          parbreak();text(lang:"en")[#strong(a.name_en) #a.biography_en]
        }
        if authorval(a,"email")!="" {[　#link("mailto:"+a.email,a.email)]}
      }))
    })
  }
}

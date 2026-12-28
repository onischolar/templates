#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:),slots: (:)) = {
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in ("",none,(),[])
  let blind=get("is_blind")==true
  let authors=if blind {()} else {get("authors",d:())}
  let nm(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let pool=authors.map(own).flatten()
  let units=pool.map(u=>u.name).dedup()
  let address(k)={
    let q=pool.find(u=>u.name==k and has(u.at("name_en",default:"")))
    if q==none {k} else {q.name_en}
  }
  let email(e)=link("mailto:"+e,e.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let fn=latin-serif
  let pitch=23.4pt
  let at(c,s:10pt,weight:"regular")=text(font:fn,size:s,top-edge:s,bottom-edge:0pt,weight:weight,lang:"en",region:"NZ",c)
  let block-line(c,s:10pt,below:0pt,above:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set par(justify:false,leading:pitch - s,spacing:pitch - s,first-line-indent:0pt)
    c
  })
  let section(s)=block-line(at(s,weight:"bold"),above:14pt,below:3pt,sticky:true)
  set document(title:meta.title,author:authors.map(nm))
  set page(paper:"a4",margin:(left:30mm,right:25mm,top:25mm,bottom:20mm),
    header:none,footer-descent:10mm,footer:context {
      align(center,move(dy:-18.89pt,emph(at(counter(page).display("1"),s:8pt))))
    })
  set text(font:fn,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en",region:"NZ")
  set par(justify:false,first-line-indent:0pt,leading:pitch - 10pt,spacing:pitch - 10pt)
  set par.line(numbering:n=>at(str(n),s:10pt),numbering-scope:"document",number-margin:left,number-clearance:14pt)
  set heading(numbering:none)
  show heading: it=>block(width:100%,sticky:true,above:22pt,below:13.4pt,{
    if it.level<=2 {at(it.body,weight:"bold")} else {emph(it.body)}
  })
  show ref: it=>if it.form=="normal" and it.element!=none and it.element.func()==heading {
    link(it.element.location(),it.element.body)
  } else {it}
  set table(stroke:(_,y)=>(top:if y==0 {.5pt},bottom:if y==0 {.5pt}),inset:(x:4pt,y:2pt))
  show table: t=>block(breakable:true,stroke:(bottom:.5pt),t)
  show table: set par.line(numbering:none)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure.caption:it=>align(left,block-line([#it.supplement #it.counter.display(it.numbering): #it.body],sticky:it.kind==table))
  show figure.where(kind:table):f=>{
    if f.caption!=none {block(width:100%,sticky:true,below:f.gap,align(left,f.caption))}
    set align(center)
    show block:set block(breakable:true)
    f.body
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry: it=>[]
  let note-kind=<nzjfs-endnote>
  let note-tag(i)=label("nzjfs-end-"+str(i))
  let marker(i)=numbering("a",i)
  let endnotes()=context {
    let notes=query(note-kind)
    if notes.len()>0 {
      section([Endnotes])
      block-line(for (j,n) in notes.enumerate() {
        if j>0 {h(.65em)}
        [#metadata(none)#note-tag(j+1)#super(link(n.location(),marker(j+1))) #n.value]
      })
    }
  }
  block-line(align(center,at(meta.title,s:18pt,weight:"bold")),s:18pt,below:12pt,sticky:true)
  if authors.len()>0 {
    block-line(align(center,authors.map(a=>{
      let refs=if units.len()>1 {own(a).map(u=>u.name).dedup().map(k=>str(units.position(x=>x==k)+1)).join(",")} else {""}
      let star=if a.at("corresponding",default:false)==true {"*"} else {""}
      at([#nm(a)#if refs+star!="" {super(refs+star)}],s:12pt)
    }).join(", ")),s:12pt,below:6pt)
    for (i,k) in units.enumerate() {
      block-line(align(center,emph(at([#if units.len()>1 {super(str(i+1));h(.3em)}#address(k)],s:9pt))),s:9pt)
    }
    for a in authors {
      let e=a.at("email",default:"")
      if has(e) {block-line(align(center,at({ if a.at("corresponding",default:false)==true {"*"}; [#nm(a): #email(e)] },s:9pt)),s:9pt)}
    }
  }
  let parts=(("Background","abstract_background"),("Methods","abstract_methods"),("Results","abstract_results"),("Conclusions","abstract_conclusions"))
  let completed=parts.filter(p=>has(get(p.last())))
  if completed.len()>0 or "abstract" in slots {
    section([Abstract])
    if completed.len()>0 {
      for (title,key) in completed {block-line([#strong(title): #get(key)],below:8pt)}
    } else {
      show footnote: f => [(#f.body)]
      slots.abstract
    }
  }
  let kw=get("keywords_list",d:())
  if kw.len()>0 {block-line([#strong[Keywords:] #kw.sorted(key:k=>lower(k)).join("; ")],above:11pt,below:11pt)}
  show footnote:n=>context {
    let j=query(selector(note-kind).before(here(),inclusive:false)).len()+1
    [#metadata(n.body)#note-kind#super(link(note-tag(j),marker(j)))]
  }
  let prose(c) = {
    set par(spacing: pitch - 10pt + 8pt)
    show table: set par(spacing: pitch - 10pt)
    show figure.caption: set par(spacing: pitch - 10pt)
    c
  }
  prose(slots.body)
  let decls=(("List of abbreviations","abbreviations"),("Competing interests","competing_interests"),("Funding","funding_statement"),("Authors’ contributions","author_contributions"))
  let existing=decls.filter(p=>has(get(p.last())) and (not blind or p.last()=="abbreviations"))
  if existing.len()>0 or (not blind and "acknowledgements" in slots) {
    section([Declarations])
    for (name,key) in existing {section(name);get(key);parbreak()}
    if not blind and "acknowledgements" in slots {section([Acknowledgements]);slots.acknowledgements}
  }
  endnotes()
  if slots.at("bibliography",default:none) not in (none,[]) {
    section([References])
    { {set par(first-line-indent:0pt,leading:pitch - 10pt,spacing:pitch - 10pt,hanging-indent:.3in);
slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:.3in,leading:pitch - 10pt,entry-spacing:pitch - 10pt)}}
  }
  if "appendix" in slots {prose(slots.appendix)}
}

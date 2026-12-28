#import "/__oni__/prelude.typ": latin-serif
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://www.zotero.org/styles/oscola")
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      set block(above: step, below: step);it
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in ("",none,(),[])
  let checking=get("output_part",d:"complete")=="complete"
  let blind=get("is_blind")==true
  let authors=if blind {()} else {get("authors",d:())}
  let nm(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let pool=authors.map(own).flatten()
  let ids=pool.map(u=>u.name).dedup()
  let addr(k)={
    let preferred=pool.find(u=>u.name==k and has(u.at("name_en",default:"")))
    if preferred==none {k} else {preferred.name_en}
  }
  let mail(e)=link("mailto:"+e,e.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let fontset=("Garamond",) + latin-serif
  let body-size=11.5pt
  let pitch=13.95pt
  let raw-head=get("short_title")
  let running-title=if has(raw-head) {raw-head} else {""}
  let run-author=if authors.len()>0 and has(get("running_author")) {get("running_author")} else {""}
  let head=if has(run-author) and has(running-title) {run-author+", "+running-title} else {run-author+running-title}
  let template-width=595.45pt
  let side=127.45pt
  set document(title:meta.title,author:authors.map(nm))
  set page(width:template-width,height:841.7pt,margin:(left:side,right:side,top:86.4pt,bottom:212.4pt),
    header-ascent:18.35pt,footer:none,
    header:context {
      let p=counter(page).get().first()
      if p>1 {
        set text(font:fontset,size:9pt,top-edge:9pt,bottom-edge:0pt,lang:"en",region:"GB")
        set par(justify:false,first-line-indent:0pt)
        if calc.even(p) {align(left,str(p))}
        else {
          grid(columns:(1fr,auto),column-gutter:9pt,
            if measure(box(head)).width < template-width - 2*side - 22pt {head}else{[]},str(p))
        }
      }
    })
  set text(font:fontset,size:body-size,top-edge:body-size,bottom-edge:0pt,lang:"en",region:"GB")
  set par(justify:true,first-line-indent:0pt,leading:pitch - body-size,spacing:pitch - body-size)
  set heading(numbering:"I.A.i.a.")
  show heading: h=>block(width:100%,above:11pt,below:5pt,sticky:true,{
    set par(justify:false,first-line-indent:0pt)
    let b=h.body
    let literal=b.has("text") and b.text.match(regex("^[IVXLCDM]+(\\.[A-Za-z]+){0,3}\\.\\s"))!=none
    let wording=if h.numbering!=none and not literal {[#counter(heading).display(h.numbering) #b]} else {b}
    strong(wording)
  })
  show quote.where(block:true): q=>block(width:100%,above:pitch,below:pitch,pad(left:.26in,q.body))
  set footnote.entry(indent:0pt,gap:1pt)
  show footnote.entry:set text(font:fontset,size:11pt,top-edge:11pt,bottom-edge:0pt,lang:"en",region:"GB")
  show footnote.entry:set par(justify:false,first-line-indent:0pt,leading:2.25pt,spacing:2.25pt)
  show footnote.entry: e=>context {
    let anchor=e.note.location()
    let no=numbering(e.note.numbering,..counter(footnote).at(anchor))
    block(width:100%,breakable:true,{
      set par(justify:false,first-line-indent:0pt,hanging-indent:18.7pt,leading:2.25pt,spacing:2.25pt)
      [#box(width:18.7pt,super(link(anchor,no)))#e.note.body]
    })
  }
  let targets=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link: it=>if not other-style and (it.dest in targets) {it.body} else {it}
  block(width:100%,below:pitch,sticky:true,align(center,meta.title))
  if authors.len()>0 {
    let private-notes=()
    if ids.len()>0 {private-notes.push(ids.map(addr).join("; "))}
    for a in authors {
      let e=a.at("email",default:"")
      if has(e) {private-notes.push([#nm(a): #mail(e)])}
    }
    if has(get("author_bio")) {private-notes.push(get("author_bio"))}
    if has(get("completion_date")) {private-notes.push(get("completion_date"))}
    if has(get("funding_statement")) {private-notes.push(get("funding_statement"))}
    if "acknowledgements" in slots {private-notes.push(slots.acknowledgements)}
    block(width:100%,below:pitch,align(center,[
      #authors.map(nm).join(", ")#if private-notes.len()>0 {footnote(numbering:_=>"*",private-notes.join(linebreak()))}
    ]))
    if private-notes.len()>0 {counter(footnote).update(0)}
  }
  if "abstract" in slots {
    block(width:100%,below:pitch,pad(left:28.35pt,{
      set par(justify:true,first-line-indent:0pt)
      block(width:100%,below:4pt,sticky:true,strong[Abstract])
      slots.abstract
    }))
  }
  {
    set par(spacing:pitch - body-size + 5pt)
    show figure.caption:set par(spacing:pitch - body-size)
    show table:set par(spacing:pitch - body-size)
    slots.body
  }
  if "appendix" in slots {slots.appendix}
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default:none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let lang = meta.at("lang", default:"en-GB")
    let notice = if lang in ("zh-TW","zh-HK","zh-Hant") {
      if checking{[手錄參考文獻（僅供核對，不屬於投稿稿）]}else{[本刊採隨文註釋，不列文末參考文獻表。選擇「核對稿」查看手錄書目，將引用放入相應註釋。]}
    }else if meta.at("lang_code",default:"en")=="zh"{
      if checking{[手录参考文献（仅供核对，不属于投稿稿）]}else{[本刊采用随文注释，不列文末参考文献表。选择「核对稿」查看手录书目，将引用放入相应注释。]}
    }else{
      if checking{[Manual references — checking copy only; not part of the submission]}else{[This journal uses notes, not an end-of-text reference list. Select Checking copy to view manually entered references and cite the relevant sources in their notes.]}
    }
    block(width:100%,above:5pt,below:5pt,text(style:"italic",notice))
    if checking{manual-bib}
  }
}

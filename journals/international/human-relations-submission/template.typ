#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title","review-copy","cover","data-sheet","manuscript")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:4),heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt,leading:10pt,spacing:15.6pt,justify:false)
  show heading: set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:2): set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:3): it=>[#text(weight:"regular",style:"italic",it.body) #h(1em)]
  show heading.where(level:4): set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:5): set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:6): set text(size:12pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt,sticky:true)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) {block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  }
  let section(t,k) = {
    if available(k) {heading(numbering:none,t);s(k);parbreak()}
  }
  let keywords() = {
    if meta.keywords_list.len()>0 {block([#emph[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let abstract() = {section("Abstract","abstract");keywords()}
  let ident() = {
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    for a in authors {
      block(width:100%,sticky:true,strong(a.name))
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      for field in (units.join("; "),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")) {
        if has(field) {block(field)}
      }
      if a.at("corresponding",default:false) {block([Corresponding author])}
    }
    if has(g("short_title")) {block([Short title: #g("short_title")])}
    if has(g("word_count")) {block([Word count: #g("word_count")])}
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let private() = {
    section("Acknowledgements","acknowledgements")
    section("Funding","funding")
    section("Declaration of competing interest","conflicts")
    section("Author contributions","author-contributions")
    section("Ethics statement","ethics")
    section("Data availability","data-availability")
    section("AI use statement","ai-declaration")
    section("Author biographies","biography")
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography") {render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
      else {s("bib_manual")}
    }
  }
  let flow(x) = {if has(x){oni-run-in-headings(x,levels:(3,))}}
  let appendices() = {
    if available("appendix"){
      pagebreak(weak:true)
      flow(s("appendix"))
    }
  }
  let endnote-counter = counter("submission-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry: it=>[]
  show footnote: it => context {
    context {
      let i = counter(footnote).at(it.location()).first()
      [#metadata((index:i,body:it.body))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]
    }
  }
  let endnotes(include-manual:true) = context {
    let entries = query(<submission-endnote>).map(e => e.value)
    if entries.len()>0 or (include-manual and available("notes")) {
      if include-manual {pagebreak(weak:true)}
      heading(numbering:none)[Notes]
      for e in entries {
        block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#super(str(e.index)) #e.body])
      }
      if include-manual and available("notes") {s("notes")}
    }
  }

  let fnum(f) = counter(figure.where(kind:f.kind)).at(f.location()).first()
  let dest(k,n) = label("submission-display-"+(if k==table{"table"}else{"image"})+"-"+str(n))
  show ref: r => context {
    let f = r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and query(<submission-deferred>).any(x => x.value.origin==f.location()) {
      let name = if r.supplement==auto { f.supplement } else {r.supplement}
      link(dest(f.kind,fnum(f)),[#if name!=none{[#name ]}#numbering(f.numbering,fnum(f))])
    } else {r}
  }
  let alt-list(c) = {
    if c==none {return ()}
    if c.func()==image { return if has(c.at("alt",default:none)) {(c.alt,)}else{()} }
    let result=()
    if "children" in c.fields() { for child in c.children {result += alt-list(child)} }
    if "body" in c.fields() { result += alt-list(c.body) }
    result
  }
  let mark(f) = context {
    let p = oni-parts(f)
    if p==none { return f }
    let n=fnum(f)
    block(width:100%,above:12pt,below:12pt,align(center,link(dest(f.kind,n),[Insert #f.supplement #numbering(f.numbering,n) about here])))
    [#metadata((origin:f.location(),kind:f.kind,n:n,lab:numbering(f.numbering,n),body:p.body,title:p.title,translated:p.translated,note:p.note,supplement:f.supplement,alt:alt-list(p.body)))<submission-deferred>]
  }
  let mark-table(t)=context{
    pdf.artifact([#metadata((origin:t.location(),kind:table,raw:true,body:t))<submission-deferred>#block(width:100%,above:12pt,below:12pt,align(center,[Insert unnumbered table about here]))])
  }
  let deferred(k) = context {
    for item in query(<submission-deferred>).map(x=>x.value).filter(x => x.kind==k) {
      pagebreak(weak:true)
      set par(first-line-indent:0pt)
      if item.at("raw",default:false){item.body;continue}
      [#metadata(none)#dest(k,item.n)]
      let caption() = {
        if item.title!=none {
          block(width:100%,above:0pt,below:8pt,sticky:k==table,strong([#item.supplement #item.lab]))
          block(width:100%,below:8pt,sticky:k==table,item.title)
        }
        if item.kind==image and false and item.alt.len()>0 {
          block(width:100%,below:8pt,[#strong[Alt text:] #item.alt.join("; ")])
        }
      }
      if k==table {caption()}
      if k==table{
        counter("display-note").update(0)
        {
          show footnote:n=>context{
            counter("display-note").step()
            context{
              let j=counter("display-note").get().first()
              pdf.artifact([#metadata((owner:item.n,index:j,body:n.body))<display-note>])
              super(str(j))
            }
          }
          item.body
        }
        context for n in query(<display-note>).map(m=>m.value).filter(n=>n.owner==item.n){
          block(width:100%,above:4pt,[#super(str(n.index)) #n.body])
        }
      }else{item.body}
      if k==image {v(8pt); caption()}
      if item.translated!=none {block(above:6pt,item.translated)}
      if item.note!=none {block(above:5pt,item.note)}
    }
  }

  let manuscript-body() = {
    show figure.where(kind:image): mark
    show figure.where(kind:table): mark
    show table:mark-table
    flow(s("body"))
  }
  set footnote.entry(separator:none) if mode in ("figures","tables","figure-captions")
  show footnote.entry:e=>context if not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let artwork(k,legends:false)={
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
        let p=oni-parts(f)
        if p!=none and f.kind==k{
          let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
          pdf.artifact([#metadata((raw:false,body:p.body,n:n,supplement:f.supplement,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,alt:f.at("alt",default:none)))<export-art>])
        }
      }
      show table:t=>if k==table{context{pdf.artifact([#metadata((raw:true,body:t))<export-art>])}}
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact([#s("body") #s("tables") #s("figures")])
    }
    counter(footnote).update(0)
    context for (i,x) in query(<export-art>).map(m=>m.value).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if x.raw{x.body;continue}
      if legends{
        block(width:100%,above:8pt,[#if x.n!=none{strong([#x.supplement #x.n. ])}#x.title])
      }else{
        figure(x.body,kind:k,supplement:x.supplement,numbering:if x.n==none{none}else{n=>x.n},caption:x.title,alt:x.alt)
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  if mode=="title" {first-title();if named{ident();private()}}
  else if mode=="supplement" {first-title(t:[Supplementary material]);first-title();flow(s("supplement"))}
  else if mode=="cover" {first-title(t:[Cover letter]);if named{ident();s("cover-letter");section("AI use statement","ai-declaration")}}
  else if mode=="figure-captions" {first-title(t:[Figure legends]);artwork(image,legends:true);parbreak();flow(s("figure-captions"))}
  else {
    first-title()
    if named{ident()}
    abstract()
    if available("abstract") and available("body"){pagebreak(weak:true)}
    manuscript-body()
    endnotes()
    if named{private()}else{section("AI use statement","ai-declaration")}
    refs()
    appendices()
    deferred(table)
    deferred(image)
    if mode=="review-copy"{section("Supplementary material","supplement")} else if mode == "manuscript" {
      if slots.at("supplement", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary material: Submit this separately.", "补充材料需另交。", "補充材料須另行提交。")))
    }
    }
  }
  if mode not in ("manuscript","review-copy") {endnotes(include-manual:false)}
  if mode=="supplement" and (available("supplement")){refs()}
}

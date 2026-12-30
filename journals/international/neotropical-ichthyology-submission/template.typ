#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","ai-disclosure","ethics-statement","competing-interests"){k+"-blind"}else{k},default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=g("document_mode",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let part(k,label,required:false)=if required or has(s(k)){heading(numbering:none,level:1,label);s(k)}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let initials(a)=a.name.split(" ").filter(has).map(x=>upper(x.at(0))).join()
  set document(title:meta.title,author:if mode in ("manuscript","review-copy","cover"){authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:right+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:1):h=>block(width:100%,above:12pt,below:8.7pt,sticky:true,strong(upper(h.body)))
  show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)):h=>[#strong[#h.body.] ]
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,stroke:(_,y)=>(top:if y==0{.5pt}else{none},bottom:if y==0{.5pt}else{none}),inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set math.equation(numbering:"(1)")
  let title-line()=if has(meta.title){block(width:100%,align(center,strong(meta.title)))}
  let author-contact(a)={
    if has(a.at("email",default:"")){link("mailto:"+a.email,a.email)}
    if has(a.at("orcid",default:"")){[, ORCID #a.orcid]}
    if a.at("corresponding",default:false){[ (corresponding author)]}
  }
  let author-front()=if named{
    block(width:100%,authors.enumerate().map(((i,a))=>[#{if i>0{if i==authors.len()-1{[ and ]}else{[, ]}}}#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}]).join())
    for (i,u) in orgs.enumerate(){
      let people=authors.filter(a=>units(a).len()>0 and units(a).first()==u)
      block(width:100%,[#super(str(i+1)) #u#if people.len()>0{[. ]}#people.map(a=>[#{if people.len()>1{[(#initials(a)) ]}}#author-contact(a)]).join(", ")])
    }
    for a in authors{
      if units(a).len()==0{block(width:100%,[#a.name: #author-contact(a)])}
      if has(a.at("address",default:"")) and a.address not in units(a){block(width:100%,[#a.name: #a.address])}
      if has(a.at("present_address",default:"")){block(width:100%,[#a.name — Present address: #a.present_address])}
      if has(a.at("note",default:"")){block(width:100%,[#a.name — #a.note])}
    }
  }
  let abstracts()={
    if has(s("abstract")){block(width:100%,[#strong[Abstract:] #s("abstract")])}
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.sorted(key:lower).join(", ")])}
    let pt=g("translation_language",d:"pt")=="pt"
    if has(s("abstract-translated")){block(width:100%,[#strong(if pt{[Resumo:]}else{[Resumen:]}) #s("abstract-translated")])}
    if has(g("keywords_translated")){block(width:100%,[#strong(if pt{[Palavras chave:]}else{[Palabras clave:]}) #g("keywords_translated").split(regex("\\s*,\\s*")).filter(has).sorted(key:lower).join(", ")])}
    if has(g("running_title")){block(width:100%,[*Running-title:* #g("running_title")])}
  }
  let refs-list()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  let note-parts(it)={
    if it.func()==footnote{(it.body,)}
    else if it.has("children"){it.children.map(note-parts).flatten()}
    else if it.has("body"){note-parts(it.body)}
    else{()}
  }
  let inline-notes(content)={
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>]); [ (#f.body)]}
    content
  }
  show footnote.entry:f=>context {if not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let caption(x)={
    if x.n!=none or x.title!=none{block(width:100%,sticky:true,[#strong(if x.kind==table{[TABLE]}else{[FIGURE]}) #strong[#x.n.] #if x.title!=none{x.title}])}
    if x.translated!=none{x.translated}
    if x.note!=none{x.note}
    if x.kind==table{for n in note-parts(x.body){block(n)}}else{x.footnotes}
  }
  let table-body(body)={
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    body
  }
  let source-art(content, inline-cues:false, scope:"main") = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((scope:scope,kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if inline-cues{
          if f.kind==table{block(width:100%,align(right,strong([TABLE #n])))}
          else{block(width:100%,align(right,strong([FIGURE #n])))}
        }
      }
    }
    show table:t=>{
      pdf.artifact({
        [#metadata((scope:scope,kind:table,n:none,supplement:[Tab.],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]
        if inline-cues{align(right,strong([TABLE — supplied separately]))}
      })
    }
    if inline-cues{content}else{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      show footnote.entry: _=>none
      content
    }
  }
  let main-body()=oni-run-in-headings(s("body"),levels:(2,3,4,5,6))
  let appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:12pt,below:8.7pt,sticky:true,strong([#[Appendix] #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let supplemental()={
    appendix()
    part("supporting-information",[Supporting information])
  }
  let collected()=source-art({main-body();s("tables");s("figures")})
  let separate-art(kind,legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.scope=="main" and (legends or x.kind==kind))
    for (i,x) in items.enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      if legends or x.kind==table{caption(x)}
      if not legends{
        if x.kind==table{table-body(x.body)}else{align(center,x.body);caption(x)}
      }
    }
  }
  let statements()={
    part("data-availability",[Data availability statement],required:true)
    part("ai-disclosure",[AI statement],required:true)
    part("ethics-statement",[Ethical statement],required:true)
    part("competing-interests",[Competing interests],required:true)
    if named{part("author-contributions",[Author contributions],required:true);part("funding",[Funding information],required:true)}
  }
  let cover()=if named{title-line();author-front();part("cover-letter",[Cover letter])}
  if mode=="cover"{cover()}
  else if mode in ("tables-file","figures-file","legends-file"){
    set footnote.entry(separator:none)
    collected()
    if mode=="legends-file"{part("table-legends",[Additional table captions]);part("figure-legends",[Additional figure captions])}
    separate-art(if mode=="tables-file"{table}else{image},legends:mode=="legends-file")
  }else if mode=="supplement"{inline-notes(supplemental());refs-list()}
  else{
    title-line();author-front();abstracts()
    if mode=="manuscript"{
      inline-notes(source-art({main-body();s("tables");s("figures")},inline-cues:true))
      if has(s("appendix")) or has(s("supporting-information")){source-art(supplemental(),scope:"supplement")}
    }else{
      show: oni-figures.with(layout:p=>{
        if p.kind==table{p.captions;v(6pt,weak:true);table-body(p.body);if p.note!=none{p.note};for n in note-parts(p.body){block(n)}}
        else{oni-figure-layout(p)}
      })
      inline-notes({main-body();s("tables");s("figures")})
    }
    if named{part("acknowledgements",[Acknowledgements])}
    refs-list()
    statements()
    if mode=="manuscript"{
      context if query(<export-art>).any(m=>m.value.scope=="main"){pagebreak(weak:true);heading(numbering:none)[Table and figure captions];separate-art(image,legends:true)}
      part("table-legends",[Additional table captions])
      part("figure-legends",[Additional figure captions])
      if has(s("appendix")) or has(s("supporting-information")){block(width:100%,emph([Supporting information is supplied separately.]))}
      if named and has(s("cover-letter")){block(width:100%,emph([Cover letter is supplied separately.]))}
    }else{
      part("table-legends",[Additional table captions])
      part("figure-legends",[Additional figure captions])
      inline-notes(supplemental())
      if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
    }
  }
}

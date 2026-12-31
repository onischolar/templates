#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let tr(en,pt)=en
  show: oni-academic-defaults
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability","ai-disclosure","ethics-statement") {k+"-blind"} else {k}, default: none)
  let get(k, default: "") = meta.at(k, default: default)
  let filled(v) = v not in (none, [], [ ], "")
  let has(k) = filled(slot(k))
  let mode = get("document_mode", default: "manuscript")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}).filter(x => x != "").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let designated=authors.filter(a=>a.at("corresponding",default:false))
  let contacts=if designated.len()>0{designated}else{authors.filter(a=>filled(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>filled(a.at("email",default:""))).len()))}
  let part(k, title, titled: true) = if has(k) {
    let nodes = slot(k).fields().at("children", default: (slot(k),))
    if titled and not nodes.any(h => h.func() == heading and (h.fields().at("level", default: auto) == 1 or (h.fields().at("level", default: auto) == auto and h.fields().at("depth", default: 1) == 1))) {
      if k.starts-with("abstract-") {block(sticky:true,strong(title))} else {heading(numbering: none, title)}
    }
    slot(k)
    parbreak()
  }
  let field(k,label)=if filled(get(k)){block(width:100%,[#strong(label) #get(k)])}
  let lead = 15.6pt
  let space = 15.6pt
  set document(title: meta.title, author: if mode in ("manuscript","review-copy","title-page"){authors.map(a=>a.name)}else{()})
  set page(paper: "a4", margin: 3cm, numbering: "1", number-align: bottom + right, header:none)
  set text(font: ("Times New Roman",)+latin-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt, hyphenate: false)
  set par(first-line-indent: 0pt, leading: lead, spacing: space, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: space + 6pt, below: lead, sticky: true)
  show heading.where(level: 2).or(heading.where(level: 3)): set text(size: 12pt, weight:"regular",style: "italic")
  show heading.where(level:4).or(heading.where(level:6)): set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:5): set text(size:12pt,weight:"regular")
  show footnote.entry: set text(size: 12pt)
  show footnote.entry: set par(leading: lead, spacing: lead)
  set figure(numbering: "1", gap: 7pt)
  set figure.caption(separator: [. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above: space, below: space)
  show table: set text(font:("Arial",)+latin-sans,size:9pt)
  show figure.caption: set text(size:12pt)
  set table(align:left+top,inset:(x:4pt,y:2pt),stroke:(_,y)=>(top:if y==0{.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table.cell: set par(first-line-indent: 0pt, leading: 1.35pt, spacing: 1.35pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 12pt, below: 12pt)
  let title-line(abbrev:false)=if filled(meta.title){block(width:100%,below:12pt,sticky:authors.len()>0,text(size:12pt,weight:"bold",[#meta.title#if abbrev and has("abbreviations"){footnote(slot("abbreviations"))}]))}
  let author-line() = if authors.len() > 0 {
    block(width: 100%, below: 8pt, {
      for (i, a) in authors.enumerate() {
        if i > 0 { if i == authors.len()-1 { [ #tr("and","e") ] } else { [, ] } }
        a.name
        let markers = units(a).map(u => numbering("a", all-units.position(x => x == u)+1))
        if markers.len() > 0 {super(markers.join(","))}
        if a in contacts {super("*")}
        if filled(a.at("note",default:"")) or filled(a.at("present_address",default:"")){footnote([#a.at("note",default:"")#if filled(a.at("present_address",default:"")){[ #tr("Present address","Endereço atual"): #a.present_address]}])}
      }
    })
    for (i,u) in all-units.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
    for a in authors.filter(a=>filled(a.at("address",default:"")) and a not in contacts and a.address not in units(a)){block(width:100%,[#a.name: #a.address])}
    for a in contacts {
      [*#tr("Corresponding author","Autor correspondente"):* #a.name]
      let e = a.at("email", default: "")
      if filled(e){[, #link("mailto:" + e, e)]}
      if filled(a.at("address",default:"")){[, #a.address]};if filled(a.at("phone",default:"")){[, #a.phone]}
      parbreak()
    }
  }
  let refs-list()=if has("bibliography") or has("bib_manual"){
    heading(numbering:none,tr("References","Referências"))
    if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead+1pt)}
    else{slot("bib_manual")}
  }
  let source-art(content, inline-cues:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if inline-cues{
          if f.kind==table{block(width:100%,emph([#f.supplement #n: supplied separately.]))}
          else{block(width:100%,emph([#f.supplement #n: #tr("supplied separately.","enviada separadamente.")]))}
        }
      }
    }
    show table:t=>{
      pdf.artifact({
        [#metadata((kind:table,n:none,supplement:tr("Table","Tabela"),body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]
        if inline-cues{emph([Table supplied separately.])}
      })
    }
    if inline-cues{content}else{
      set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      show footnote.entry: _=>none
      content
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(7pt,weak:true)}
    table-body(p.body)
    if not p.above{v(7pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let separate-art(kind, legends:false)=context {
    for (i,x) in query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:not legends,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let appendix() = {
      if has("appendix") {
        let ap=slot("appendix")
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
            set heading(supplement:tr("Appendix","Apêndice"),numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:space,below:lead,sticky:true,strong([#tr("Appendix","Apêndice") #letter. #if h.body!=tr("Appendix","Apêndice"){h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,tr("Appendix","Apêndice"))}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let abstracts()={
    let items=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]))+ (("abstract-objective",[Objective]),("abstract-sources",[Sources]),("abstract-summary",[Summary of the findings]))
    let items=items+(("abstract-conclusions",[Conclusions]),)
    if has("abstract") or items.any(x=>has(x.first())){
      heading(numbering:none,tr("Abstract","Resumo"))
      if get("article_type",default:"original")=="review"{for (k,_) in items{if has(k){block(width:100%,slot(k))}}}else{for (k,label) in items{if has(k){block(width:100%,[#strong(label): #slot(k)])}}}
      slot("abstract")
      if has("trial-registration"){block(width:100%,[*Trial registration:* #slot("trial-registration")])}
    }else if has("trial-registration"){part("trial-registration",[Trial registration])}
    if meta.keywords_list.len()>0{block(width:100%,[#strong(tr("Keywords","Palavras-chave")): #meta.keywords_list.join("; ")])}
  }
  let author-details(ack:true)=if named{
    for a in authors{if filled(a.at("orcid",default:"")){block(width:100%,[#a.name — ORCID: #a.orcid])};if a not in contacts and filled(a.at("email",default:"")){block(width:100%,[#a.name: #a.email])}}
    field("correspondence_address",tr("Correspondence address:","Endereço para correspondência:"))
    field("running_title",[Short title:]);part("potential-reviewers",[Suggested reviewers])
    field("index_institution",[Indexing institution:])
    field("word_count",[Main text word count:])
    field("abstract_word_count",[Abstract word count:])
    field("table_figure_count",[Tables and figures:])
    part("correspondence",tr("Correspondence","Correspondência"))
    part("prepublication-contact",[Contact for pre-publication])
    part("author-credentials",[Authors’ highest academic degrees and Lattes CVs])
    part("author-details",[Additional author information])
    if ack{part("acknowledgements",tr("Acknowledgments","Agradecimentos"))}
    part("funding",tr("Financial support","Suporte financeiro"))
    part("competing-interests",tr("Conflicts of interest","Conflitos de interesse"))
    if mode=="review-copy"{part("author-contributions",[Authors’ contributions])}
  }
  let declaration()=if named{title-line();author-line();part("author-declaration",[Author declaration]);part("cover-letter",[Cover letter])}
  let body-with-ethics()={
    let b=slot("body")
    let parts=b.at("children",default:(b,))
    let method(n)=n.func()==heading and lower(number-text(n.body)) in ("methods","materials and methods","material and methods","methodology","métodos","materiais e métodos","material e métodos","metodologia")
    let has-method=parts.any(method)
    let done=false
    for e in parts{
      if not has-method and not done and has("ethics-statement") and e.func()==heading and lower(number-text(e.body)) in ("results","discussion","resultados","discussão"){
        heading(numbering:none,tr("Methods","Métodos"));heading(level:2,numbering:none,tr("Ethical Considerations","Considerações éticas"));slot("ethics-statement");done=true
      }
      e
      if not done and has("ethics-statement") and method(e){heading(level:2,numbering:none,tr("Ethical Considerations","Considerações éticas"));slot("ethics-statement");done=true}
    }
    if not done and has("ethics-statement"){heading(numbering:none,tr("Methods","Métodos"));heading(level:2,numbering:none,tr("Ethical Considerations","Considerações éticas"));slot("ethics-statement")}
  }
  let inline-notes(content)={
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>]); [ (#f.body)]}
    content
  }
  if mode=="author-declaration"{declaration()}
  else if mode=="title-page"{title-line();author-line();author-details()}
  else if mode=="contributions"{if named{title-line();part("author-contributions",[Authors’ contributions])}}
  else if mode in ("figures-file","tables-file","legends-file") {
    set footnote.entry(separator:none)
    source-art(("body","tables","figures").map(k=>slots.at(k,default:[])).join())
    source-art(appendix())
    if mode=="legends-file"{part("figure-legends",tr("Figure legends","Legendas das figuras"))}
    separate-art(if mode=="tables-file"{table}else{image},legends:mode=="legends-file")
  }else if mode=="supplement"{title-line();if named and authors.len()>0{block(authors.map(a=>a.name).join(", "))};counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);set figure(numbering:"1S");part("supporting-information",[Supplementary material]);slot("supplementary");slot("supplement")}
  else if mode=="response"{if named{part("reviewer-response",[Response to reviewers])}}
  else{
    title-line();field("running_title",[Running title:])
    if named{author-line()}
    if mode=="review-copy"{author-details(ack:false)}
    abstracts()
    part("abbreviations",[Abbreviations])
    if mode=="manuscript"{
      inline-notes(source-art({body-with-ethics();slot("tables");slot("figures");appendix()},inline-cues:true))
    }else{
      inline-notes({body-with-ethics();part("tables",[Tables]);part("figures",[Figures]);appendix()})
    }
    part("data-availability",tr("Data Availability Statement","Disponibilidade dos dados"))
    part("ai-disclosure",[Declaration of the use of generative AI and AI-assisted technologies in the writing process])
    if mode=="review-copy" and named{part("acknowledgements",[Acknowledgments])}else{part("acknowledgements-blind",[Acknowledgments]);part("competing-interests-blind",[Conflict of interest]);part("funding-blind",[Financial support])}
    if has("bibliography") or has("bib_manual"){pagebreak(weak:true)}
    refs-list()
    if mode=="manuscript"{
      context if query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none,tr("Figure legends","Legendas das figuras"));separate-art(image,legends:true)}
      part("figure-legends",tr("Additional figure legends","Legendas adicionais das figuras"))
      context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);heading(numbering:none)[Table titles];separate-art(table,legends:true)}
      if has("supporting-information") or has("supplementary") or has("supplement"){block(width:100%,emph(tr("Supporting information is supplied separately.","Material suplementar enviado separadamente.")))}
      if named and ("funding","competing-interests","author-contributions","author-credentials","author-details","prepublication-contact","correspondence").any(has){block(width:100%,emph([Author details are provided on the separate title page.]))}
      if named and has("author-declaration"){block(width:100%,emph([The author declaration is supplied separately.]))}
    }else{
      part("figure-legends",tr("Additional figure legends","Legendas adicionais das figuras"))
      part("supporting-information",tr("Supporting information","Material suplementar"));slot("supplementary");slot("supplement")
      if named{part("author-declaration",[Author declaration]);part("cover-letter",[Cover letter]);part("reviewer-response",[Response to reviewers])}
    }
  }
}

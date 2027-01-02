#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","competing-interests","funding","author-contributions","ethics-statement","consent","trial-registration","ai-declaration") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let target=g("target_journal",d:"mce")
  let double-spaced=target=="taap" or g("double_spacing",d:false)
  let a = if meta.is_blind { () } else { meta.authors }
  let cor(x)=if target in ("qsr","geomorphology","aeolian","jsg"){x==(a.filter(y=>y.at("corresponding",default:false))+a.filter(y=>has(y.at("email",default:"")))).first(default:none)}else{x.at("corresponding",default:false)}
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    if has(g("correspondence")){block(width:100%,g("correspondence"))}
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or cor(x){
        block(width:100%,[#if cor(x){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if (target=="jmbbm" or g("include_orcid",d:false)) and has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if cor(x){super("*")}#if x in author-notes{footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
    if not meta.is_blind and has(s("group-authorship")){block(width:100%,[On behalf of #s("group-authorship")])}
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:if double-spaced{15.6pt}else{9pt},spacing:if double-spaced{15.6pt}else{8pt},justify:false,first-line-indent:0pt)
  set heading(numbering:if target in ("virus-short","mcn"){none}else{"1.1"})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:if double-spaced{20pt}else{12pt},below:if double-spaced{15.6pt}else{6pt},sticky:true)
  show heading.where(level:2):set text(size:11pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption: set par(first-line-indent:0pt,leading:if target=="taap"{15.6pt}else{3pt},spacing:if target=="taap"{15.6pt}else{3pt},justify:false)
  show figure.caption: set text(size:if target=="taap"{12pt}else{9pt})
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:if target=="taap"{12pt}else{9pt})
  show table.cell: set par(leading:if target=="taap"{15.6pt}else{3pt},spacing:if target=="taap"{15.6pt}else{3pt},first-line-indent:0pt)
  show footnote.entry: set text(size:if target=="taap"{12pt}else{8pt})
  show footnote.entry: set par(first-line-indent:0pt,leading:if target=="taap"{15.6pt}else{2pt})
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let capture-figure(f)=context {
    let p=oni-parts(f)
    if p==none and target in ("jmbbm","qsr","geomorphology","aeolian","jsg"){p=(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}
    if p!=none {
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
    }
  }
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): capture-figure
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=str(counter("export-table-note").get().first())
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
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false, main-captions:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if main-captions and (items.len()>0 or has(s("figure-legends"))){heading(numbering:none)[Figure captions]}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends or target=="jmbbm"{x.footnotes}
    }
    if main-captions{s("figure-legends")}
  }
  let render-appendix() = {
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
            show heading.where(level:1): h=>block(width:100%,above:if double-spaced{20pt}else{12pt},below:if double-spaced{15.6pt}else{6pt},sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  if part in ("figures","tables","captions"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(s("body"))
    source-art(s("tables"))
    source-art(s("figures"))
    source-art(render-appendix())
    if part=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  let cover()=if not meta.is_blind {
    author-front()
    sec("cover-letter",[Cover letter])
    sec("cover-related-work",[Relevant prior publications])
  }
  if part=="cover-letter"{cover();return}
  if part=="title-page"{author-front();return}
  if part=="declaration"{author-front();sec("competing-interests",[Declaration of competing interest]);return}
  if part in ("preview","main"){
    show figure.where(kind:image):f=>context{
      if part=="main" and target=="jmbbm"{capture-figure(f)}else if part=="main"{
        let p=oni-parts(f)
        block(width:100%,breakable:true,{
          if p!=none{block(width:100%,sticky:true,p.captions);if p.note!=none{p.note};p.footnotes}
          else if f.caption!=none{block(width:100%,sticky:true,f.caption)}
          text(style:"italic",[Figure supplied as a separate artwork file.])
        })
      }else{f}
    }
    author-front()
    if has(s("abstract")) or has(s("trial-registration")){
      heading(numbering:none,outlined:false,level:1,if target in ("mce","mcn","mi","taap","ejcb","fgb","gene","fisheries","arid","ppees","cbpa","behavioural-processes","tissue-and-cell","bab","jmbbm","qsa","rsase","rsase-short","awr","qsr","geomorphology","aeolian","jsg"){[Abstract]}else{[Summary]})
      s("abstract")
      if has(s("trial-registration")){parbreak();[#strong[Trial registration:] #s("trial-registration")];parbreak()}
    }
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(g("word_count")){block(width:100%,text(size:10pt,[Word count: #g("word_count")]))}
    sec("notation",[Nomenclature])
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let ethics()={
      if has(s("ethics-statement")){heading(level:2,numbering:none,[Ethics approval]);s("ethics-statement")}
      if has(s("consent")){heading(level:2,numbering:none,[Consent]);s("consent")}
    }
    if target=="virus-short"{
      show heading:h=>[#h.body. ]
      nodes.join();if has(s("ethics-statement")){s("ethics-statement")};if has(s("consent")){s("consent")}
    }else if method!=none{
      let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1)
      let stop=if next==none{nodes.len()}else{method+1+next}
      nodes.slice(0,stop).join();ethics();nodes.slice(stop).join()
    }else{nodes.join();if has(s("ethics-statement")) or has(s("consent")){heading(numbering:none,[Ethical considerations]);ethics()}}
    if has(s("funding")){sec("funding",[Funding])}else if not meta.is_blind and g("funding_status",d:false){heading(numbering:none,[Funding]);[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}
    sec("author-contributions",[CRediT authorship contribution statement]);sec("competing-interests",[Declaration of competing interest]);sec("data-availability",[Data availability])
    sec("tables",[Tables]);sec("figures",[Figures]);render-appendix()
    if not meta.is_blind{sec("group-members",[Group members])}
    sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])
    if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
    bib([References],if target=="taap"{12pt}else{11pt},if target=="taap"{15.6pt}else if double-spaced{14.3pt}else{4pt})
    if part=="main" and target=="jmbbm"{separate-art(image,legends:true,main-captions:true)}else if part=="main" and has(s("figure-legends")){sec("figure-legends",[Figure captions])}
    if part == "main" and target!="jmbbm" {
      if not meta.is_blind and (has(s("cover-letter")) or has(s("cover-related-work"))){block(width:100%,if target=="aeolian"{[Cover-letter information is entered in the submission system and retained in the complete proof.]}else{[The cover letter is submitted separately.]})}
      let notices=(
        ("highlights",[Highlights are supplied in a separate file.]),
        ("graphical-abstract",[The graphical abstract is supplied in a separate file.]),
        ("supplementary",[Supplementary material is supplied in a separate file.]),
        ("author-biographies",[The biographies are supplied in a separate file.]),
      )
      for (key,note) in notices{
        if has(s(key)) and (key!="author-biographies" or not meta.is_blind){block(width:100%,above:6pt,below:6pt,text(style:"italic",note))}
      }
    }
  }
  if part=="preview" and not meta.is_blind and (has(s("cover-letter")) or has(s("cover-related-work"))){pagebreak(weak:true);cover()}
  if part=="highlights" or (part=="preview" and has(s("highlights"))) {
    if part=="preview"{pagebreak(weak:true)}
    sec("highlights",[Highlights])
  }
  if part=="graphical-abstract" {
    set page(width:13cm,height:auto,margin:0pt,numbering:none)
    show figure:it=>it.body
    s("graphical-abstract")
  }else if part=="preview" and has(s("graphical-abstract")){
    pagebreak(weak:true)
    sec("graphical-abstract",[Graphical abstract])
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))) {
    if part=="preview"{pagebreak(weak:true)}
    sec("supplementary",[Supplementary material])
    if part=="supplement" and has(s("supplementary")) {bib([References],if target=="taap"{12pt}else{11pt},if target=="taap"{15.6pt}else if double-spaced{14.3pt}else{4pt})}
  }
  if part=="preview" and has(s("figure-legends")) {
    pagebreak(weak:true)
    sec("figure-legends",[Figure captions])
  }
  if not meta.is_blind and (part=="biographies" or (part=="preview" and has(s("author-biographies")))) {
    if part=="preview" {pagebreak(weak:true)}
    sec("author-biographies",[Author biographies])
  }
}

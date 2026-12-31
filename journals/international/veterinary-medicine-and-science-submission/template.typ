#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","ethics-statement","consent","ai-declaration","competing-interests","funding","permission") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: meta.title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>numbering("1",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label)=if has(s(k)){
    heading(numbering:none,outlined:false,level:1,label)
    s(k)
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    if has(g("correspondence")){block(width:100%,g("correspondence"))}
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      let degrees=()
      block(width:100%,below:8pt,a.enumerate().map(((i,x))=>[#x.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x.at("equal_contribution",default:false){super("†")}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("1",i+1)) #u.name]))}
      if a.any(x=>x.at("equal_contribution",default:false)){block([#text("†") These authors contributed equally to this work.])}
      for x in a{if has(x.at("note",default:"")){block([#x.name: #x.note])};if has(x.at("present_address",default:"")){block([#x.name — Present address: #x.present_address])}}
    }
    contact()
    if not meta.is_blind{if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}}
  }
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,hyphenate:false,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:12pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:18pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"normal")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:8.7pt,spacing:1.8pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:8.7pt,spacing:1.8pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  set table(inset:(x:4pt,y:4pt))
  let source-art(content, main:false, tables:true, appendix:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if f.kind==table and not tables{f;return}
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,appendix:appendix,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if main{block(width:100%,above:6pt,below:6pt,if f.kind==image{if n==none{[An image is supplied as a separate file.]}else{[#f.supplement #n is supplied as a separate file.]}}else if n==none{[An item is included at the end of this manuscript.]}else{[#f.supplement #n is included at the end of this manuscript.]})}
      }
    }
    show table:t=>if not tables{t}else{pdf.artifact([#metadata((kind:table,appendix:appendix,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>#if main{block(above:6pt,below:6pt,[An unnumbered table is included at the end of this manuscript.])}])}
    if main{show footnote:f=>context {pdf.artifact([#metadata(f.location())<health-inline-note>]);h(0.25em,weak:true);[(#f.body)]};content}else{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<health-inline-note>).any(m=>m.value==f.note.location()){f}}
  let sym(n)=("†","‡","§","¶").at(calc.rem(n - 1,4)) * calc.ceil(n/4)
  let table-body(body,after:[])=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=sym(counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    after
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
      table-body(p.body,after:if not p.above{v(6pt,weak:true);p.captions}else{[]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{table-body(oni-figure-layout(p))}
  })
  let separate-art(kind, legends:false, items: none)=context {
    let items=if items==none{query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.appendix)}else{items}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      let captions={if caption!=none{block(width:100%,above:6pt,caption)};if x.translated!=none{block(x.translated)}}
      if not legends and kind==table{
        if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
        if x.translated!=none{block(width:100%,below:4pt,x.translated)}
        table-body(x.body)
      }else if legends{
        captions
        if x.note!=none{block(x.note)}
      }else{
        captions
        table-body(align(center,x.body))
        if x.note!=none{block(x.note)}
      }
      if kind==table and x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let render-appendix() = {
      if has(s("appendix")) {
        let pieces=s("appendix").at("children",default:(s("appendix"),))
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          counter(heading).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:18pt,below:8pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  let kind=g("article_type",d:"original")
  let original=kind=="original"
  let title()=if has(meta.title){block(width:100%,below:10pt,text(size:16pt,weight:"bold",meta.title))}
  let title-page()={
    let cat=g("research_category",d:"unspecified")
    if meta.is_blind{title()}else{author-front()}
    block([#strong[Research category:] #if cat=="unspecified"{[Not supplied.]}else{(unspecified:"Select category",cats:"Cats",dogs:"Dogs",equine:"Equine",exotics:"Exotics",fish:"Fish",other:"Other",pigs:"Pigs",poultry:"Poultry",reptiles:"Reptiles",rodents:"Rodents",ruminants:"Ruminants",education:"Veterinary education",zoo:"Zoo animals").at(cat,default:"Other")}])
    if has(g("short_title")){block([#strong[Running title:] #g("short_title")])}
    if not meta.is_blind{
      sec("acknowledgements",[Acknowledgements]);sec("author-contributions",[CRediT author contributions])
      sec("ethics-statement",[Ethics statement])
    }
    heading(numbering:none)[Funding]
    if has(s("funding")){s("funding")}else{[Not supplied.]}
    heading(numbering:none)[Data availability]
    if has(s("data-availability")){s("data-availability")}else{[Not supplied.]}
    if part=="title-page"{sec("competing-interests",[Conflict of interest statement]);sec("consent",[Patient consent]);sec("permission",[Permission to reproduce material]);sec("trial-registration",[Clinical trial registration]);sec("ai-declaration",[AI disclosure])}
  }
  let abs()={
    let fields=(("background",[Background]),("objectives",[Objectives]),("methods",[Methods]),("results",[Results]),("conclusions",[Conclusions]))
    if has(s("abstract")) or fields.any(x=>has(s(x.first()))) or has(s("trial-registration")){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (key,label) in fields{if has(s(key)){if original{block(width:100%,[#strong[#label:] #s(key)])}else{s(key);parbreak()}}}
      if has(s("trial-registration")){block([#strong[Trial registration:] #s("trial-registration")])}
    }
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.sorted().join("; ")])}

  }
  let main-body()=s("body")
  let disclosures()={
    heading(numbering:none)[Conflict of interest statement]
    if has(s("competing-interests")){s("competing-interests")}else{[Not supplied.]}
    sec("consent",[Patient consent]);sec("permission",[Permission to reproduce material]);sec("ai-declaration",[AI disclosure])
  }
  let graphical-summary()={
    title()
    if a.len()>0{block(a.map(x=>[#x.name#if x.at("corresponding",default:false){super("*")}]).join(", "))}
    sec("graphical-abstract-text",[Graphical abstract])
  }
  if part=="title-page"{title-page();return}
  if part=="graphical-summary"{graphical-summary();return}
  if part=="graphical-image"{s("graphical-abstract");return}
  if part=="cover"{
    title()
    let key=if meta.is_blind{"cover-letter-blind"}else{"cover-letter"}
    sec(key,[Cover letter]);if not meta.is_blind{sec("suggested-reviewers",[Suggested reviewers])};return
  }
  if part=="response"{if not meta.is_blind{sec("reviewer-response",[Response to reviewers])};return}
  if part in ("figures","tables","captions"){
    source-art(main-body());source-art(s("tables"));source-art(s("figures"));source-art(render-appendix(),appendix:true)
    if part=="captions"{heading(numbering:none)[Figure legends]}
    context{separate-art(if part=="tables"{table}else{image},legends:part=="captions",items:query(<export-art>).map(m=>m.value).filter(x=>x.kind==(if part=="tables"{table}else{image})))}
    if part=="captions"{s("figure-legends")};return
  }
  if part=="supplement"{sec("supplementary",[Supplementary material]);bib([References],12pt,8.7pt);return}
  if meta.is_blind{title();if has(s("funding")){sec("funding",[Funding])};if has(s("data-availability")){sec("data-availability",[Data availability])}}else{title-page()}
  abs()
  if part=="main"{source-art(main-body(),main:true);source-art(s("tables"),main:true);source-art(s("figures"),main:true)}
  else{show footnote:f=>context {pdf.artifact([#metadata(f.location())<health-inline-note>]);h(0.25em,weak:true);[(#f.body)]};main-body();s("tables");s("figures")}
  disclosures()
  if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);bib([References],12pt,8.7pt)}
  if part=="main"{
    context{let all=query(<export-art>).map(m=>m.value);let ts=all.filter(x=>x.kind==table);let ims=all.filter(x=>x.kind==image);if ts.len()>0{pagebreak(weak:true);separate-art(table,items:ts)};if ims.len()>0 or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure legends];separate-art(image,legends:true,items:ims);s("figure-legends")}}
    source-art(render-appendix(),main:true,appendix:true,tables:false)
    if has(s("supplementary")){block([Supporting information is supplied separately.])}
    if has(s("graphical-abstract-text")) or has(s("graphical-abstract")){block([Graphical abstract files are supplied separately.])}
  }else if part=="preview"{
    sec("figure-legends",[Figure legends]);render-appendix();if has(s("graphical-abstract-text")) or has(s("graphical-abstract")){graphical-summary();s("graphical-abstract")};sec("supplementary",[Supporting information]);if not meta.is_blind{sec("cover-letter",[Cover letter]);sec("suggested-reviewers",[Suggested reviewers]);sec("reviewer-response",[Response to reviewers])}
  }
}

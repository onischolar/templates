#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","ethics-statement","consent","ai-declaration","competing-interests") {k+"-blind"} else {k}, default: [])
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
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      let degrees=g("author_degrees").split(";")
      block(width:100%,below:8pt,a.enumerate().map(((i,x))=>[#x.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x.at("equal_contribution",default:false){super("†")}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("1",i+1)) #u.name]))}
      if a.any(x=>x.at("equal_contribution",default:false)){block([#text("†") These authors contributed equally to this work.])}
      for x in a{if has(x.at("note",default:"")){block([#x.name: #x.note])};if has(x.at("present_address",default:"")){block([#x.name — Present address: #x.present_address])}}
    }
    contact()
    if not meta.is_blind{sec("author-credentials",[Author information]);if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}}
  }
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,hyphenate:false,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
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
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:1.8pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:1.8pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  set table(inset:(x:4pt,y:4pt))
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let alt-note(p)={
    let values=image-alt-values(p.body).filter(a=>a not in (none,"") and a!=alt-plain(p.title)).dedup()
    block(width:100%,above:4pt,[#strong[Alt text:] #if values.len()==0{[Not supplied.]}else{values.join("; ")}])
  }
  let source-art(content, main:false, tables:true, appendix:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if f.kind==table and not tables{f;return}
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,appendix:appendix,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if main{
          if f.kind==image{
            if n!=none or p.title!=none{block(width:100%,above:6pt,below:2pt,[#strong[#f.supplement #n.] #if p.title!=none{p.title}])}
            if p.translated!=none{block(p.translated)}
            alt-note(p)
            if p.note!=none{block(p.note)}
            p.footnotes
          }else{
            block(width:100%,above:6pt,below:6pt,if n==none{[A table is supplied separately.]}else{[#f.supplement #n is supplied separately.]})
          }
        }
      }
    }
    show table:t=>if not tables{t}else{pdf.artifact([#metadata((kind:table,appendix:appendix,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>#if main{block(above:6pt,below:6pt,[An unnumbered table is supplied separately.])}])}
    if main{content}else{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<health-inline-note>).any(m=>m.value==f.note.location()){f}}
  let sym(n)=numbering("a",n)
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
    }else if p.kind==image{p.words;p.body;p.captions;alt-note(p);if p.note!=none{block(p.note)};p.footnotes}else{table-body(oni-figure-layout(p))}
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
        alt-note(x)
        if x.note!=none{block(x.note)}
      }else{
        table-body(align(center,x.body))
      }
      if kind==table and x.note!=none{block(x.note)}
      if kind==table or legends{x.footnotes}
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
  let kind=g("article_type",d:"full")
  let letter=kind in ("letter","reply")
  let title()=if has(meta.title){block(width:100%,below:10pt,text(size:16pt,weight:"bold",meta.title))}
  let title-page()={
    if meta.is_blind{title()}else{author-front()}
    if meta.keywords_list.len()>0 and not letter{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if not meta.is_blind{
      if has(g("social_profile")){block([#strong[Social media / LinkedIn:] #g("social_profile")])}
      for (k,label) in (("competing-interests",[Conflicts of interest]),("funding",[Funding]),("author-contributions",[Author contributions (CRediT)]),("ethics-statement",[Ethical approval declaration]),("consent",[Informed consent declaration]),("ai-declaration",[Use of artificial intelligence])){
        if k!="author-contributions" or not letter or has(s(k)){
          heading(numbering:none,label)
          if has(s(k)){s(k)}else if k in ("competing-interests","funding"){[None declared.]}else{[Not applicable.]}
          parbreak()
        }
      }
      sec("acknowledgements",[Acknowledgements]);sec("data-availability",[Data availability]);sec("trial-registration",[Clinical trial registration]);sec("permissions",[Permissions])
    }
  }
  let abs()={
    let fields=(("background",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusion]))
    let filled=has(s("abstract")) or fields.any(x=>has(s(x.first()))) or has(s("level-of-evidence")) or has(s("translated-abstract"))
    if letter and part=="main"{
      if filled or meta.keywords_list.len()>0{block([Letters do not require an abstract or keywords; supplied entries are retained in the complete proof.])}
    }else{
      if filled{
        heading(numbering:none)[Abstract]
        if has(s("abstract")){s("abstract");parbreak()}
        for (key,label) in fields{if has(s(key)){if kind in ("full","review"){block(width:100%,[#strong[#label:] #s(key)])}else{s(key);parbreak()}}}
        if has(s("level-of-evidence")){block([#strong[Level of evidence:] #s("level-of-evidence")])}
      }
      sec("translated-abstract",[Translated abstract])
      if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
    }
  }
  let main-body()={
    if letter{block([Dear Editor,])}
    if kind=="short" and part=="main"{show heading:h=>block(width:100%,h.body);s("body")}else{s("body")}
    if letter and not meta.is_blind{
      for x in a{block([#x.name #if units(x).len()>0{[, #units(x).map(u=>u.name).join("; ")]}#if has(x.at("email",default:"")){[, #x.email]}])}
    }
  }
  if part=="title-page"{title-page();return}
  if part=="cover"{
    if not meta.is_blind{title();sec("cover-letter",[Submission letter]);sec("submission-confirmations",[Author confirmations]);contact()}
    return
  }
  if part=="response"{if not meta.is_blind{sec("reviewer-response",[Response to reviewers])};return}
  if part=="graphical"{s("graphical-abstract");return}
  if part=="checklist"{s("reporting-checklist");return}
  if part in ("figures","tables","captions"){
    source-art(main-body());source-art(s("tables"));source-art(s("figures"));source-art(render-appendix(),appendix:true)
    if part=="captions"{heading(numbering:none)[Figure captions]}
    context{separate-art(if part=="tables"{table}else{image},legends:part=="captions",items:query(<export-art>).map(m=>m.value).filter(x=>x.kind==(if part=="tables"{table}else{image})))}
    if part=="captions"{s("figure-legends")};return
  }
  if part=="supplement"{sec("supplementary",[Supplementary material]);bib([References],12pt,15.6pt);return}
  if not meta.is_blind{
    title-page()
    if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}
  }
  if meta.is_blind or has(s("body")) or has(s("abstract")){title()}
  abs()
  if part=="main"{source-art(main-body(),main:true);source-art(s("tables"),main:true);source-art(s("figures"),main:true);source-art(render-appendix(),main:true,appendix:true)}
  else{main-body();s("tables");s("figures");render-appendix()}
  bib([References],12pt,15.6pt)
  sec("figure-legends",[Additional figure legends])
  if part=="main"{
    if has(s("supplementary")){block([Supplementary material is supplied separately.])}
    if has(s("graphical-abstract")){block([The graphical abstract is supplied separately.])}
    if has(s("reporting-checklist")){block([The reporting checklist is supplied separately.])}
  }else if part=="preview"{
    sec("supplementary",[Supplementary material]);sec("graphical-abstract",[Graphical abstract]);sec("reporting-checklist",[Reporting checklist])
    if not meta.is_blind{sec("cover-letter",[Submission letter]);sec("submission-confirmations",[Author confirmations]);sec("reviewer-response",[Response to reviewers])}
  }
}

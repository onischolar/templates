#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","ethics-statement","consent","ai-declaration") {k+"-blind"} else {k}, default: [])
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
      if has(x.at("orcid",default:"")){block(width:100%,text(size:9pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:18pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x.at("equal_contribution",default:false){super("†")}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:9pt,[#super(numbering("1",i+1)) #u.name]))}
      if a.any(x=>x.at("equal_contribution",default:false)){block([#text("†") These authors contributed equally to this work.])}
      for x in a{if has(x.at("note",default:"")){block([#x.name: #x.note])};if has(x.at("present_address",default:"")){block([#x.name — Present address: #x.present_address])}}
    }
    contact()
  }
  set page(paper:"a4",margin:(x:19.05mm,y:25.4mm),numbering:"1",number-align:center)
  set text(font:("Times New Roman",)+latin-serif,hyphenate:false,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:1.8pt,spacing:5pt,justify:true,first-line-indent:(amount:2em,all:true))
  set heading(numbering:(..n)=>numbering("1.1",..n.pos())+if n.pos().len()==1{"."}else{""})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"normal")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  set table(stroke:(x:none,y:1pt),inset:(x:4pt,y:4pt))
  let source-art(content, main:false, tables:true, appendix:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if f.kind==table and not tables{f;return}
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,appendix:appendix,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if main{block(width:100%,above:6pt,below:6pt,if n==none{[An item is supplied separately.]}else if f.kind==table{[#f.supplement #n is supplied separately.]}else{[#f.supplement #n is supplied as a separate file.]})}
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
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:10pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(supplement:[Appendix Table])
            show figure.where(kind:image): set figure(supplement:[Appendix Fig.])
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  let kind=g("article_type",d:"original")
  let article-label=(original:[Original Research],review:[Review],"mini-review":[Mini Review],"systematic-review":[Systematic Review],"short-communication":[Short Communication],"case-report":[Case Report],letter:[Letter to the Editor],commentary:[Commentary],"rapid-report":[Rapid Report],news:[News and Views],editorial:[Editorial],"meeting-report":[Meeting Report]).at(kind,default:[Original Research])
  if part=="graphical-abstract"{show figure.where(kind:image):f=>f.body;s("graphical-abstract");return}
  if part=="cover"{if not meta.is_blind{sec("cover-letter",[Cover letter]);contact()};return}
  if part=="response"{if not meta.is_blind{sec("reviewer-response",[Response to reviewers])};return}
  if part in ("figures","captions"){
    source-art(s("body"));source-art(s("tables"));source-art(s("figures"));source-art(render-appendix(),appendix:true)
    if part=="captions"{heading(numbering:none)[Figure Legends];s("figure-legends")}
    context{separate-art(image,legends:part=="captions",items:query(<export-art>).map(m=>m.value).filter(x=>x.kind==image))}
    return
  }
  if part=="supplement"{sec("supplementary",[Supplementary Materials]);bib([References],12pt,1.8pt);return}
  block(above:0pt,below:6pt,text(style:"italic",article-label))
  author-front()
  if part=="title-page"{return}
  let abstract-fields=if kind=="case-report"{
    (("background",[Background]),("cases",[Case(s)]),("conclusions",[Conclusion]))
  }else{(("background",[Background]),("methods",[Methods]),("results",[Results]),("conclusions",[Conclusions]))}
  let abs-all=(("background",[Background]),("methods",[Methods]),("results",[Results]),("conclusions",[Conclusions]),("cases",[Case(s)]))
  if has(s("abstract")) or abs-all.any(x=>has(s(x.first()))) or has(s("trial-registration")){
    if kind in ("letter","news","editorial") and part!="preview"{block([An abstract is not required for this article type; it is retained in Complete proof.])}
    else{
    heading(numbering:none)[Abstract]
    if has(s("abstract")){s("abstract");parbreak()}
    if kind in ("original","systematic-review","case-report"){
      for (key,label) in abstract-fields{if has(s(key)){block(width:100%,[#strong[#label:] #s(key)])}}
      let unused=abs-all.filter(x=>not abstract-fields.any(y=>y.first()==x.first()) and has(s(x.first())))
      if unused.len()>0 and part=="preview"{for (key,label) in unused{block([#strong[#label:] #s(key)])}}
      else if unused.len()>0{block([Additional abstract fields remain in Complete proof.])}
    }else{
      abs-all.map(x=>s(x.first())).filter(has).join([ ])
      parbreak()
    }
    if has(s("trial-registration")){block([#strong[Clinical Trial Registration:] #s("trial-registration")])}
    }
  }
  if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
  let manuscript-body()={
    let b=s("body")
    let nodes=if has(b){b.at("children",default:(b,))}else{()}
    let in-method=false
    let done=false
    let is-method(e)=e.func()==heading and e.at("depth",default:0)==1 and e.body in ([Methods],[Materials and Methods],[Methodology])
    for e in nodes{
      if in-method and e.func()==heading and e.at("depth",default:0)==1 and not done{sec("ai-declaration",[Declaration of generative AI use]);done=true}
      e
      if is-method(e){in-method=true}
    }
    if not done{sec("ai-declaration",[Declaration of generative AI use])}
  }
  if part=="main"{
    source-art(manuscript-body(),main:true,tables:false)
    source-art({s("tables");s("figures")},main:true,tables:false)
    source-art(render-appendix(),main:true,tables:false,appendix:true)
  }else{manuscript-body();s("tables");s("figures");render-appendix()}
  if not meta.is_blind{sec("acknowledgements",[Acknowledgments]);sec("author-contributions",[Author Contributions])}
  sec("ethics-statement",[Ethics Approval and Consent to Participate]);sec("consent",[Consent])
  if not meta.is_blind{
    sec("funding",[Funding])
    heading(numbering:none)[Conflicts of Interest]
    if has(s("competing-interests")){s("competing-interests")}else if g("conflict_status")=="none"{[The author(s) declare(s) no Conflicts of Interests.]}
  }
  sec("data-availability",[Data Availability Statement])
  if part=="preview"{
    sec("supplementary",[Supplementary Materials])
    if has(s("graphical-abstract")){{show figure.where(kind:image):f=>f.body;sec("graphical-abstract",[Graphical abstract])}}
  }
  else if has(s("supplementary")){block([Supplementary materials are supplied separately.])}
  if part!="preview" and has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
  bib([References],12pt,1.8pt)
  if part=="main"{context{let images=query(<export-art>).map(m=>m.value).filter(x=>x.kind==image);if images.len()>0 or has(s("figure-legends")){heading(numbering:none)[Figure Legends];separate-art(image,legends:true,items:images);s("figure-legends")}}}
  else{sec("figure-legends",[Figure Legends])}
  if part=="preview" and not meta.is_blind{sec("cover-letter",[Cover letter]);sec("reviewer-response",[Response to reviewers])}
}

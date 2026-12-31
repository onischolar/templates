#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("data-availability","ethics-statement","competing-interests","consent-participate","funding") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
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
    let val=g("correspondence")
    if has(val){block(width:100%,val)}
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if g("include_orcid",d:false) and has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  set page(paper:"a4",margin:(left:90pt,right:90pt,top:72pt,bottom:72pt),numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:8.7pt,spacing:8.7pt,justify:true,first-line-indent:0pt)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:14.15pt) if g("line_numbers",d:true) and g("document_part",d:"main") in ("main","preview","title-page")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:14pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set footnote(numbering:n=>"*"*n)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(numbering:"I",supplement:[Tab.])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption: set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  // Collect original numbered figures and raw tables only in the separate export.
  let source-art(content, main:false, eaddenda:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,eaddenda:eaddenda))<export-art>])
      if main and not eaddenda{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[appears after the references.]}else{[is supplied separately.] }])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],eaddenda:eaddenda))<export-art> #if main and not eaddenda{block([Table appears after the references.])}])
    if main{content}else{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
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
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false, tail:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.eaddenda)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=str(i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:8.7pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  let title-line()=if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
  let disclosures()={
    if has(s("competing-interests")){sec("competing-interests",[Conflict of Interest])}
    else if not meta.is_blind and g("conflict_status",d:"unspecified")=="none"{block([*Conflict of Interest:* None declared.])}
    else if meta.is_blind{heading(numbering:none)[Conflict of Interest];[Withheld for anonymous review.]}
    else{heading(numbering:none)[Conflict of Interest]}
  }
  let title-page()={
    set par(leading:1.8pt,spacing:1.8pt,justify:false)
    heading(numbering:none)[Title]
    if has(meta.title){meta.title;parbreak()}
    if has(g("running_title")){heading(numbering:none)[Running title];g("running_title");parbreak()}
    if not meta.is_blind{
      if a.len()>0{
        heading(numbering:none)[Authors]
        a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if has(x.at("orcid",default:"")){[ (ORCID: #x.orcid)]}#if x in author-notes{footnote([#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join([, ])
        parbreak()
        heading(numbering:none)[Affiliation(s)]
        for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u.name])}
      }
    }
    heading(numbering:none)[Type of Article]
    [Original Article#if has(g("study_design")){[ – #g("study_design")] }]
    if has(g("word_count")){block([Character count: #g("word_count")])}
    if not meta.is_blind{
      heading(numbering:none)[Corresponding author]
      contact()
      if has(g("phone")){block([Telephone: #g("phone")])}
      if has(g("fax")){block([Fax: #g("fax")])}
    }
  }
  let body-only()={
    let b=s("body")
    let nodes=if not has(b){()}else if b.has("children"){b.children}else{(b,)}
    let method(c)=c.func()==heading and c.at("depth",default:1)==1 and c.body in ([Methods],[Materials and methods],[Materials and Methods],[METHODS])
    let found=false
    for x in nodes{
      x
      if not found and method(x) and has(s("statistical-analysis")){
        heading(level:2,numbering:none)[Statistical analysis]
        s("statistical-analysis");parbreak();found=true
      }
    }
    if not found and has(s("statistical-analysis")){
      heading(level:1,numbering:none)[Statistical analysis]
      s("statistical-analysis");parbreak()
    }
  }
  let manuscript-body()={body-only();s("tables");s("figures")}
  let cover-image()={
    show figure.where(kind:image):set figure(numbering:none,outlined:false,supplement:[Cover figure])
    s("cover-figure")
    if has(s("cover-figure-caption")){block([*Cover figure.* #s("cover-figure-caption")])}
  }
  if part in ("figures","tables","captions","supplement"){
    set footnote.entry(separator:none)
    if part=="supplement"{title-line();render-appendix();sec("supplementary",[Supplementary material]);bib([References],12pt,8.7pt)}
    else{
      source-art(manuscript-body())
      if part=="captions"{sec("figure-legends",[Additional figure captions])}
      separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    }
    return
  }
  if part=="cover-figure"{
    set page(width:11cm,height:11cm,margin:0pt,numbering:none)
    set par.line(numbering:none)
    if has(s("cover-figure")){show figure.where(kind:image):it=>it.body;s("cover-figure")}
    return
  }
  if part=="title-page"{title-page();return}
  if part=="cover"{title-line();if not meta.is_blind{contact();sec("cover-letter",[Cover letter])};return}
  if part=="response"{title-line();sec("response-to-reviewers",[Response to reviewers]);return}
  if part=="conflict"{title-line();if not meta.is_blind{disclosures()};return}
  if g("stage",d:"initial")=="revision" and has(s("response-to-reviewers")){sec("response-to-reviewers",[Response to reviewers]);pagebreak(weak:true)}
  title-page()
  let ab=(("abstract-objective",[Objective]),("abstract-methods",[Methods]),("abstract-key-results",[Results]),("abstract-conclusions",[Conclusions]))
  if has(s("abstract")) or ab.any(x=>has(s(x.first()))) or has(g("trial_registration")){
    heading(numbering:none)[Abstract]
    for (k,label) in ab{if has(s(k)){block(width:100%,[#strong(label): #s(k)])}}
    if has(s("abstract")){s("abstract");parbreak()}
    if has(g("trial_registration")){block([*Trial registration:* #g("trial_registration")])}
  }
  if meta.keywords_list.len()>0{block([*Key words:* #meta.keywords_list.join("; ")])}
  source-art(manuscript-body(),main:true)
  if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
  disclosures()
  sec("funding",[Funding])
  if not meta.is_blind and not has(s("funding")) and g("no_funding",d:false){heading(numbering:none)[Funding];[No funding was received.]}
  if not meta.is_blind{sec("author-contributions",[Authors’ contributions])}
  heading(numbering:none)[Ethical consideration]
  if has(s("ethics-statement")){s("ethics-statement");parbreak()}
  if has(s("consent-participate")){s("consent-participate");parbreak()}
  sec(if meta.is_blind{"ai-declaration-blind"}else{"ai-declaration"},[AI disclosure])
  bib([References],12pt,8.7pt)
  separate-art(table,tail:true)
  if part=="preview"{separate-art(image,tail:true);sec("figure-legends",[Additional figure legends]);cover-image()}
  else{
    pagebreak(weak:true)
    heading(numbering:none)[Figure legends]
    separate-art(image,legends:true)
    s("figure-legends")
    if has(s("cover-figure-caption")){block([*Cover figure.* #s("cover-figure-caption")])}
  }
  if part=="main" and (has(s("appendix")) or has(s("supplementary"))){block([Supplementary material is supplied separately.])}
  if part=="preview"{
    render-appendix()
    sec("supplementary",[Supplementary material])
    if g("stage",d:"initial")!="revision"{sec("response-to-reviewers",[Response to reviewers])}
    if not meta.is_blind{sec("cover-letter",[Cover letter])}
  }
}

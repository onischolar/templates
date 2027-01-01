#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("sponsor-role","data-availability","ethics-statement","competing-interests","consent-participate","consent-publication","permission","preregistration","analysis-plan","reporting-guideline","funding","author-contributions","ai-declaration") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    let val=g("correspondence")
    if has(val){block(width:100%,val)}
    if has(s("contact-details")){s("contact-details");parbreak()}
    let c=a.filter(x=>x.at("corresponding",default:false))
    if c.len()==0{let e=a.filter(x=>has(x.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x in c{[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if g("include_orcid",d:false) and has(x.at("orcid",default:"")){block(width:100%,text(size:12pt,[#x.name: #x.orcid]))}
    }
  }
  let equal=a.filter(x=>x.at("equal_contribution",default:false))
  let corresponding=a.filter(x=>x.at("corresponding",default:false))
  if corresponding.len()==0{let e=a.filter(x=>has(x.at("email",default:"")));corresponding=e.slice(0,calc.min(1,e.len()))}
  let equal-text()=if equal.len()==2{[#equal.map(x=>x.name).join(" and ") were #if g("equal_role",d:"dual-first")=="dual-first"{[dual first authors]}else{[co-senior authors]} and contributed equally to this work.]}else{[Equal contribution: #equal.map(x=>x.name).join(", ")]}
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(x.at("degree",default:"")){[, #x.degree]}#if has(x.at("position",default:"")){[, #x.position]}#if has(marks(x)){super(marks(x))}#if x in corresponding{super("*")}#if x in equal{if x==equal.first(){footnote(numbering:n=>"†",equal-text())}else{super("†")}}#if x in author-notes{footnote([#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right,header:if has(g("short_title")){align(left,g("short_title"))})
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:14pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt)
  let source-art(content, main:false, eaddenda:false, retain:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,eaddenda:eaddenda))<export-art>])
      if retain and f.kind==image{f}else if (main or retain) and not eaddenda{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[appears after the main text.]}else{[is supplied separately.]}])}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],eaddenda:eaddenda))<export-art> #if (main or retain) and not eaddenda{block([Table appears after the main text.])}])}
    if main or retain{content}else{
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
          let n=counter("export-table-note").get().first()
          let mark=("†","‡","§","¶").at(calc.rem(n - 1,4))*calc.ceil(n/4)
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
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let alt-line(body,title)={
    let values=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
    if values.len()>0{block(width:100%,[*Alt text:* #values.join("; ")])}
    else{block(width:100%,[*Alt text:* Add an image description distinct from the caption.])}
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p);if p.kind==image{alt-line(p.body,p.title)}}
  })
  let separate-art(kind, legends:false, tail:false, bare:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.eaddenda)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none and not bare{block(width:100%,above:6pt,caption);alt-line(x.body,x.title)}
      if x.translated!=none and not bare{block(x.translated)}
      if x.note!=none and not bare{block(x.note)}
      if not legends{x.footnotes}
    }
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
          {
            counter(figure.where(kind:image)).update(0)
            counter(figure.where(kind:table)).update(0)
            counter(math.equation).update(0)
            set figure(numbering:n=>letter+"."+str(n))
            set math.equation(numbering:n=>"("+letter+"."+str(n)+")")
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:8.7pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"initial")
  let kind=g("article_type",d:"original")
  let title-line()=if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
  let title-page()={
    if meta.is_blind{title-line()}else{author-front()}
    if has(g("short_title")){block([Running head: #g("short_title")])}
    if not meta.is_blind and has(g("phone")){block([Telephone: #g("phone")])}
    if has(g("word_count")){block([Main text word count: #g("word_count")])}
    if not meta.is_blind{sec("group-authorship",[Group authorship])}
  }
  let manuscript-body()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let methods=false
    let done=false
    for e in nodes{
      if methods and not done and e.func()==heading and e.at("depth",default:0)==1{sec("ai-declaration",[Use of artificial intelligence]);done=true}
      e
      if e.func()==heading and e.at("depth",default:0)==1 and e.body in ([Methods],[Materials and Methods],[Methodology]){methods=true}
    }
    if not done{sec("ai-declaration",[Use of artificial intelligence])}
  }
  if part=="title-page"{title-page();return}
  if part=="cover-letter"{title-line();if not meta.is_blind{sec("cover-letter",[Cover letter]);sec("ai-declaration",[AI disclosure])};return}
  if part=="graphical-abstract"{set page(width:127mm,height:auto,margin:0pt,numbering:none);show figure.where(kind:image):f=>f.body;s("graphical-abstract");return}
  if part in ("figures","tables","captions","supplement"){
    set footnote.entry(separator:none)
    if part!="supplement"{source-art(manuscript-body());source-art(s("tables"));source-art(s("figures"))}
    if part=="supplement"{render-appendix();sec("supplementary",[Supplementary material]);sec("reporting-checklist",[Reporting checklist]);bib([References],12pt,15.6pt)}
    else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{s("figure-legends")}}
    return
  }
  title-page()
  let ab=(("abstract-background",[Objective]),("abstract-objective",[Objective]),("abstract-design",[Design]),("abstract-setting",[Setting]),("abstract-participants",[Participants]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
  if has(s("abstract")) or ab.any(x=>has(s(x.first()))){
    if kind=="letter" and part!="preview"{block([The abstract remains in Complete proof.])}
    else{
      pagebreak(weak:true)
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      if kind in ("original","systematic-review","brief","methods","protocol"){
        let objectives=(s("abstract-objective"),s("abstract-background")).filter(has)
        if objectives.len()>0{block([#strong(g("abstract_label",d:"Objectives")): #objectives.join([ ])])}
        for (k,label) in ab.slice(2){if has(s(k)){block(width:100%,[#strong(label): #s(k)])}}
      }else{ab.map(x=>s(x.first())).filter(has).join([ ]);parbreak()}
    }
  }
  if has(g("trial_registration")){block([*Trial registration:* #g("trial_registration")])}
  s("data-identifier")
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  sec("lay-summary",[Lay summary])
  if has(s("body")) or has(s("tables")) or has(s("figures")){pagebreak(weak:true)}
  if part=="revision"{
    source-art({manuscript-body();s("tables");s("figures")},main:true)
  }else{
    source-art({manuscript-body();s("tables");s("figures")},retain:true)
  }
  sec("limitations",[Limitations])
  sec("conclusion",[Conclusions])
  if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
  sec("author-contributions",[Author contributions])
  if has(s("funding")){sec("funding",[Funding])}else if not meta.is_blind and g("no_funding",d:false){heading(numbering:none,[Funding]);[None declared.]}
  sec("sponsor-role",[Role of funding source])
  sec("data-availability",[Data availability statement])
  sec("ethics-statement",[Statement of ethics])
  sec("consent-participate",[Consent to participate])
  sec("consent-publication",[Consent for publication])
  sec("competing-interests",[Conflict of Interest Statement])
  if has(s("competing-interests"))==false and not meta.is_blind and g("conflict_status")=="none"{heading(numbering:none,[Conflict of Interest Statement]);[No conflicts of interest declared.]}
  if not meta.is_blind{sec("group-members",[Group members])}
  if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);bib([References],12pt,15.6pt)}
  if part=="preview"{source-art(render-appendix(),retain:true)}
  else if has(s("appendix")){block([Appendices are supplied in the separate supplementary material file.])}
  separate-art(table,tail:true)
  context if (part=="revision" and query(<export-art>).any(x=>x.value.kind==image)) or has(s("figure-legends")){
    pagebreak(weak:true)
    heading(numbering:none,[Figure legends])
    if part=="revision"{separate-art(image,legends:true)}
    s("figure-legends")
  }
  sec("supplement-description",[Supplementary material description])
  if part=="preview"{
    sec("supplementary",[Supplementary material])
    sec("reporting-checklist",[Reporting checklist])
    sec("graphical-abstract",[Graphical abstract])
    if not meta.is_blind{sec("cover-letter",[Cover letter])}
  }else{
    if has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
    if has(s("supplementary")) or has(s("reporting-checklist")){block([Supplementary material is supplied in the separate supporting material file.])}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("data-availability","ethics-statement","competing-interests","consent-participate","funding","ai-declaration","funder-role") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("1",orgs.position(v=>v.name==u.name)+1)).join(",")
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
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if g("include_orcid",d:false) and has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(x.at("degree",default:"")){[, #x.degree]}#if has(x.at("position",default:"")){[, #x.position]}#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("1",i+1)) #u.name]))}
    }
    for x in author-notes{block([#x.name: #x.at("note",default:"") #if has(x.at("present_address",default:"")){[Present address: #x.present_address]}])}
    contact()
  }
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:14pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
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
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<inline-body-note>).any(m=>m.value==f.note.location()){f}}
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
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt).flatten()+image-alt(c.at("body",default:none))}
  let separate-art(kind, legends:false, tail:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.eaddenda)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if kind==image and (legends or tail){
        let vals=image-alt(x.body).filter(a=>a not in (none,"") and a!=alt-plain(x.title)).dedup()
        block(width:100%,[*Alt text:* #if vals.len()>0{vals.join("; ")}else{[Not supplied.]}])
      }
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
          let letter=numbering("A",i+1)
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
  let funding()={
    if has(s("funding")){s("funding")}else if not meta.is_blind and g("no_funding",d:false){[No financial assistance was received.]}else if meta.is_blind{[Withheld for anonymous review.]}
  }
  let conflict()={
    if has(s("competing-interests")){s("competing-interests")}else if not meta.is_blind and g("conflict_status")=="none"{[None declared.]}else if meta.is_blind{[Withheld for anonymous review.]}
  }
  let title-page()={
    if meta.is_blind{title-line()}else{
      author-front()
      if has(g("phone")){block([Telephone: #g("phone")])}
      if has(g("fax")){block([Fax: #g("fax")])}
      if has(g("twitter_handles")){block([Social media: #g("twitter_handles")])}
      sec("acknowledgements",[Acknowledgments])
      heading(numbering:none,[Declaration of Interest]);conflict()
    }
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let agreement()=if not meta.is_blind{
    title-line();heading(numbering:none,[Author Agreement])
    s("author-agreement");parbreak()
    if has(s("acknowledgements")){sec("acknowledgements",[Acknowledgments])}
    heading(numbering:none,[Funding]);funding()
    sec("ethics-statement",[Ethical Statement]);sec("consent-participate",[Informed consent]);sec("ai-declaration",[AI use]);sec("author-contributions",[Author Contributions])
  }
  let cover()=if not meta.is_blind{
    title-line();sec("cover-letter",[Cover letter])
    heading(numbering:none,[Conflicts of interest]);conflict()
    heading(numbering:none,[Sources of outside support]);funding()
    contact()
  }
  let sig(level:1)={
    let sign=(([Problem or Issue],"significance-problem"),([What is Already Known],"significance-known"),([What this Paper Adds],"significance-adds"))
    heading(numbering:none,level:level,[Statement of Significance])
    table(columns:(38%,62%),..sign.map(x=>(strong(x.first()),if has(s(x.last())){s(x.last())}else{[]})).flatten())
  }
  let extras()={
    if has(s("ethics-statement")){block([*Ethical approval:* #s("ethics-statement")])}
    if has(s("consent-participate")){block([*Informed consent:* #s("consent-participate")])}
    if has(s("funder-role")){block([*Role of the funding organisation:* #s("funder-role")])}
  }
  let body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let intro(e)=e.func()==heading and e.at("depth",default:0)==1 and e.body in ([Introduction],[INTRODUCTION])
    let method(e)=e.func()==heading and e.at("depth",default:0)==1 and e.body in ([Methods],[Materials and Methods],[Participants, Ethics and Methods],[Participants, ethics and methods],[Materials and methods])
    let section(e)=e.func()==heading and e.at("depth",default:0)==1
    let in-method=false;let inserted-method=false
    let any-extra=("ethics-statement","consent-participate","funder-role").any(k=>has(s(k)))
    let method-start=nodes.position(method)
    if not nodes.any(intro){sig()}
    for e in nodes{
      if in-method and section(e){extras();in-method=false}
      if method-start==none and not inserted-method and section(e) and e.body in ([Results],[Findings],[Discussion]) and any-extra{heading(level:1,numbering:none,[Participants, Ethics and Methods]);extras();inserted-method=true}
      {show footnote:f=>context {[(#f.body)#metadata(f.location())<inline-body-note>]};source-art(e,main:true)}
      if intro(e){sig(level:2)}
      if method(e){in-method=true;inserted-method=true}
    }
    if in-method{extras()}
    if not inserted-method and any-extra{heading(level:1,numbering:none,[Participants, Ethics and Methods]);extras()}
    source-art(s("tables"),main:true);source-art(s("figures"),main:true)
  }
  if part=="title-page"{title-page();return}
  if part=="author-agreement"{agreement();return}
  if part=="conflict"{if not meta.is_blind{title-line();heading(numbering:none,[Declaration of Interest]);conflict()};return}
  if part=="cover-letter"{cover();return}
  if part=="reporting-checklist" or part=="revision-response"{title-line();sec(part,if part=="reporting-checklist"{[Reporting checklist]}else{[Detailed Response to Reviewers]});return}
  if part in ("figures","tables","captions","supplement"){
    set footnote.entry(separator:none)
    source-art(s("body"));source-art(s("tables"));source-art(s("figures"))
    if part=="supplement"{sec("supplementary",[Supplementary material]);bib([References],12pt,15.6pt)}
    else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{s("figure-legends")}}
    return
  }
  if part=="preview"{title-page();pagebreak(weak:true);title-line()}else{if meta.is_blind{title-line()}else{author-front()}}
  let ab=(("abstract-problem",[Problem]),("abstract-background",[Background]),("abstract-question",[Question, Hypothesis or Aim]),("abstract-methods",[Methods]),("abstract-findings",[Findings]),("abstract-discussion",[Discussion]),("abstract-conclusions",[Conclusion]))
  if has(s("abstract")) or ab.any(x=>has(s(x.first()))) or has(g("trial_registration")){
    heading(numbering:none,[Abstract])
    if has(s("abstract")){s("abstract");parbreak()}
    for (k,label) in ab{if has(s(k)){block(width:100%,[#strong(label): #s(k)])}}
    if has(g("trial_registration")){block([*Trial registration:* #g("trial_registration")])}
  }
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  body()
  heading(numbering:none,[Acknowledgments and Disclosures])
  if not meta.is_blind{s("acknowledgements");parbreak();s("author-contributions");parbreak()}
  block([*Funding:* #funding()]);block([*Declaration of Interest:* #conflict()])
  sec("data-availability",[Data availability])
  sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the writing process])
  bib([References],12pt,15.6pt)
  render-appendix()
  separate-art(table,tail:true)
  if part=="preview"{separate-art(image,tail:true);sec("figure-legends",[Additional figure legends]);sec("supplementary",[Supplementary material]);sec("reporting-checklist",[Reporting checklist]);sec("revision-response",[Detailed Response to Reviewers]);if not meta.is_blind{if has(s("cover-letter")){pagebreak(weak:true);cover()};if has(s("author-agreement")){pagebreak(weak:true);agreement()}}}
  else{
    context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure legends]);separate-art(image,legends:true);s("figure-legends")}
    if has(s("supplementary")){block([Supplementary material is supplied separately.])}
  }
}

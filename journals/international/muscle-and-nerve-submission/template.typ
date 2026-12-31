#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("consent-publication","data-availability","ethics-statement","competing-interests","consent-participate","funding","author-contributions","ai-declaration") {k+"-blind"} else {k}, default: [])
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
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(x.at("degree",default:"")){[, #x.degree]}#if has(x.at("position",default:"")){[, #x.position]}#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false)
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
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)

  set table(stroke:none,inset:(x:4pt,y:4pt))
  // Collect original numbered figures and raw tables only in the separate export.
  let source-art(content, main:false, eaddenda:false) = {

    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,eaddenda:eaddenda))<export-art>])
      if main and not eaddenda{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table or g("document_part",d:"initial") in ("initial","preview"){[appears after the references.]}else{[is supplied separately.] }])}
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
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt).flatten()+image-alt(c.at("body",default:none))}
  let separate-art(kind, legends:false, tail:false, bare:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.eaddenda)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none and not bare{block(width:100%,above:6pt,caption)}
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
  let kind=g("article_type",d:"clinical")
  let title-line()=if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
  let title-page()={
      if meta.is_blind{title-line()}else{author-front()}
    if not meta.is_blind and has(g("phone")){block([Telephone: #g("phone")])}
    if has(g("word_count")){block([Main text word count: #g("word_count")])}
    if has(g("abstract_word_count")){block([Abstract word count: #g("abstract_word_count")])}
    if not meta.is_blind{sec("funding",[Funding]);sec("meeting-presentation",[Prior presentation])}
    if not meta.is_blind{sec("group-authorship",[Group authorship]);sec("acknowledgements",[Acknowledgments]);}
  }
  let extras()={


  }
  let manuscript-body()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let is-method(e)=e.func()==heading and e.at("depth",default:0)==1 and e.body in ([Methods],[Materials and Methods],[Methodology])
    set heading(numbering:none)
    let done=false
    for e in nodes{e;if is-method(e) and not done{extras();done=true}}
    if not done{extras()}
  }
  if part=="title-page"{title-page();return}
  if part=="graphical-abstract"{
    let wide=g("graphical_size",d:"55x50")=="110x20"
    set page(width:if wide{110mm}else{55mm},height:if wide{20mm}else{50mm},margin:0pt,numbering:none)
    show image:set image(width:100%,height:100%,fit:"contain")
    show figure:it=>it.body
    s("graphical-abstract")
    return
  }
  if part=="cover-letter"{title-line();if not meta.is_blind{sec("cover-letter",[Cover letter]);sec("funding",[Funding source]);sec("competing-interests",[Conflicts of interest]);sec("ai-declaration",[Declaration of AI use])};return}
  if part in ("figures","tables","captions","supplement"){
    set footnote.entry(separator:none)
    source-art(manuscript-body());source-art(s("tables"));source-art(s("figures"))
    if part=="supplement"{render-appendix();set figure(numbering:"S1");sec("supplementary",[Supplementary material]);bib([References],12pt,15.6pt)}
    else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{s("figure-legends")}}
    return
  }
  title-page()
  if not meta.is_blind and (has(s("body")) or has(s("abstract"))){pagebreak(weak:true)}
  heading(numbering:none,[Ethical Publication Statement])
  if g("ethical_publication_confirmed",d:false){[We confirm that we have read the Journal’s position on issues involved in ethical publication and affirm that this report is consistent with those guidelines.]}
  heading(numbering:none,[Disclosure of Conflicts of Interest])
  if has(s("competing-interests")){s("competing-interests")}else if not meta.is_blind and g("conflict_status")=="none"{[None of the authors has any conflict of interest to disclose.]}else if meta.is_blind{[Withheld for anonymous review.]}
  sec("data-availability",[Data Availability Statement])
  if meta.is_blind{sec("funding",[Funding Statement])}
  sec("ethics-statement",[Ethics Approval Statement])
  sec("consent-participate",[Patient Consent Statement])
  sec("consent-publication",[Consent for publication])
  sec("permission",[Permission to reproduce material])
  if has(g("trial_registration")){block([*Clinical Trial Registration:* #g("trial_registration")])}
  let ab=(("abstract-background",[Introduction/Aims]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Discussion]))
  if (has(s("abstract")) or ab.any(x=>has(s(x.first()))) or has(g("trial_registration"))) {
    if kind not in ("editorial","case","letter") or part=="preview"{
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      if kind in ("clinical","clinical-short","basic","basic-short"){for (k,label) in ab{if has(s(k)){block(width:100%,[#strong(label): #s(k)])}}}else{ab.map(x=>s(x.first())).filter(has).join([ ]);parbreak()}
    }else{block([An abstract is not submitted for this article type; it is retained in the complete proof.])}
  }
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  source-art({manuscript-body();s("tables");s("figures")},main:true)
  sec("conclusion",[Conclusions])
  sec("author-contributions",[CRediT authorship contribution statement])
  sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])
  if has(s("abbreviations")){pagebreak(weak:true);sec("abbreviations",[Abbreviations])}
  bib([References],12pt,15.6pt)
  if part in ("initial","preview") and (kind!="case" or part=="preview"){render-appendix()}
  else if has(s("appendix")){if kind=="case"{block([Case reports do not accept online supplementary material; the appendix is retained in Complete proof.])}else{block([Appendices are supplied in the separate supporting material file.])}}
  if not meta.is_blind{sec("group-members",[Group members])}
  separate-art(table,tail:true)
  context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure legends]);separate-art(image,legends:true);s("figure-legends")}
  if part in ("preview","initial"){separate-art(image,tail:true,bare:true)}
  if part=="preview" or (part=="initial" and kind!="case"){sec("supplementary",[Supplementary material])}
  else if has(s("supplementary")){if kind=="case"{block([Case reports do not accept online supplementary material; it is retained in Complete proof.])}else{block([Supplementary material is submitted separately.])}}
  if part=="preview" and has(s("graphical-abstract")){{show figure.where(kind:image):f=>f.body;sec("graphical-abstract",[Graphical abstract])}}
  else if has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
  if not meta.is_blind and has(s("cover-letter")){if part=="preview"{sec("cover-letter",[Cover letter])}else{block([Cover letter is supplied separately.])}}
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("sponsor-role","data-availability","ethics-statement","competing-interests","consent-participate","funding","author-contributions","ai-declaration") {k+"-blind"} else {k}, default: [])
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
      s(k);parbreak()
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
      if g("include_orcid",d:false) and has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(x.at("degree",default:"")){[, #x.degree]}#if has(x.at("position",default:"")){[, #x.position]}#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false)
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
      if main and not eaddenda{block(width:100%,[#f.supplement #if n!=none{n} #if g("article_type",d:"original")=="letter" and g("document_part",d:"main")=="main"{[is not permitted in a Letter to the Editor; the complete proof retains it.]}else if f.kind==table{[appears after the references.]}else{[is supplied separately.] }])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],eaddenda:eaddenda))<export-art> #if main and not eaddenda{block(if g("article_type",d:"original")=="letter" and g("document_part",d:"main")=="main"{[Tables are not permitted in a Letter to the Editor; the complete proof retains this table.]}else{[Table appears after the references.]})}])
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
  let part=g("document_part",d:"main")
  let kind=g("article_type",d:"original")
  let title-line()=if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
  let title-page()={
      if meta.is_blind{title-line()}else{author-front()}
    if not meta.is_blind and has(g("phone")){block([Telephone: #g("phone")])}
    if has(g("word_count")){block([Main text word count: #g("word_count")])}
    if not meta.is_blind{sec("group-authorship",[Group authorship])}
  }
  let extras()={
    if has(s("ethics-statement")){parbreak();block([*Ethical approval:* #s("ethics-statement")])}
    if has(s("consent-participate")){block([*Informed consent:* #s("consent-participate")])}
  }
  let manuscript-body()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let is-method(e)=e.func()==heading and e.at("depth",default:0)==1 and e.body in ([Methods],[Materials and Methods],[Materials and methods],[Methodology],[Study Design and Methods],[Detailed Methods])
    let is-section(e)=e.func()==heading and e.at("depth",default:0)==1
    let method-start=nodes.position(is-method)
    let inside=false;let inserted=false
    let any-extra=has(s("ethics-statement")) or has(s("consent-participate"))
    set heading(numbering:"1.1")
    if part=="main" and kind in ("short","letter"){show heading:it=>[ #it.body. ];for e in nodes{e};if any-extra{extras()};return}
    for e in nodes{
      if inside and is-section(e){extras();inside=false}
      if method-start==none and not inserted and is-section(e) and e.body in ([Results],[Results and Discussion],[Discussion]) and any-extra{heading(level:1,numbering:none,[Materials and Methods]);extras();inserted=true}
      e
      if is-method(e){inside=true;inserted=true}
    }
    if inside{extras()}
    if not inserted and any-extra and kind!="methods"{heading(level:1,[Materials and Methods]);extras()}
    for (k,l) in (("materials-supplies",[Materials and Supplies]),("detailed-methods",[Detailed Methods]),("potential-pitfalls",[Potential Pitfalls and Trouble Shooting])){let extra=kind=="methods" and k=="detailed-methods" and any-extra and not inserted;if has(s(k)) or extra{if not nodes.any(e=>is-section(e) and e.body==l){heading(l)};s(k);parbreak();if extra{extras()}}}
  }
  if part=="title-page"{title-page();return}
  if part=="cover-letter"{title-page();if not meta.is_blind{sec("cover-letter",[Cover letter])};return}
  if part=="highlights"{sec("highlights",[Highlights]);return}
  if part=="graphical-abstract"{set page(width:13cm,height:auto,margin:5mm,numbering:none);set text(size:12pt);if has(meta.title){block(width:100%,align(center,strong(meta.title)))};show figure.where(kind:image):f=>f.body;s("graphical-abstract");return}
  if part in ("figures","tables","captions","supplement"){
    set footnote.entry(separator:none)
    source-art(manuscript-body());source-art(s("tables"));source-art(s("figures"))
    if part=="supplement"{sec("supplementary",[Supplementary material]);bib([References],12pt,15.6pt)}
    else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{s("figure-legends")}}
    return
  }
  title-page()
  let ab=(("abstract-background",[Background and purpose]),("abstract-methods",[Materials and methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
  if (has(s("abstract")) or ab.any(x=>has(s(x.first()))) or has(g("trial_registration"))) and (kind!="letter" or part=="preview"){
    heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()}
    let pieces=ab.map(x=>s(x.first())).filter(has);pieces.join([ ]);parbreak()
    if has(g("trial_registration")){parbreak();block([*Trial registration:* #g("trial_registration")])}
  }
  if kind=="letter" and part!="preview" and (has(s("abstract")) or ab.any(x=>has(s(x.first())))){[Letters do not include an abstract; the complete proof retains it.];parbreak()}
  if meta.keywords_list.len()>0{if kind!="letter" or part=="preview"{block([*Keywords:* #meta.keywords_list.join("; ")])}else{[Letters do not include keywords; the complete proof retains them.];parbreak()}}
  if part=="preview"{sec("highlights",[Highlights]);if has(s("graphical-abstract")){{show figure.where(kind:image):set figure(numbering:none,outlined:false);sec("graphical-abstract",[Graphical abstract])}}}
  source-art({manuscript-body();s("tables");s("figures")},main:true)
  sec("author-contributions",[CRediT authorship contribution statement])
  sec("data-availability",[Data availability])
  heading(numbering:none,[Funding])
  if has(s("funding")){s("funding")}else if not meta.is_blind and g("no_funding",d:false){[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}else if meta.is_blind{[Withheld for anonymous review.]}
  sec("sponsor-role",[Role of the funding source])
  heading(numbering:none,[Declaration of competing interests])
  if has(s("competing-interests")){s("competing-interests")}else if not meta.is_blind and g("conflict_status")=="none"{[The authors declare no competing interests.]}else if meta.is_blind{[Withheld for anonymous review.]}
  sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])
  if not meta.is_blind{if kind!="letter" or part=="preview"{sec("acknowledgements",[Acknowledgements])}else if has(s("acknowledgements")){parbreak();[Letters do not include acknowledgements; the complete proof retains them.];parbreak()}}
  if kind!="letter" or part=="preview"{bib([References],12pt,15.6pt);render-appendix()}else{if has(s("bibliography")) or has(s("bib_manual")){parbreak();[Letters use full citations in the text, not a reference list; the complete proof retains the bibliography.];parbreak()};if has(s("appendix")){[Letters do not include appendices; the complete proof retains the appendix.];parbreak()}}
  if not meta.is_blind{sec("group-members",[Group members])}
  if kind!="letter" or part=="preview"{separate-art(table,tail:true)}
  if part=="preview"{separate-art(image,tail:true);sec("figure-legends",[Additional figure legends]);sec("supplementary",[Supplementary material]);if not meta.is_blind{sec("cover-letter",[Cover letter])}}
  else{
    context if kind!="letter" and (query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends"))){pagebreak(weak:true);heading(numbering:none,[Figure legends]);separate-art(image,legends:true);s("figure-legends")}
    if has(s("supplementary")){block(if kind in ("short","letter"){[This article type does not permit supplementary material; the complete proof retains it.]}else{[Supplementary material is supplied separately.]})}
    if has(s("highlights")){block([Highlights are supplied separately.])}
    if has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("funding","competing-interests","ethics-statement","consent"){k+"-blind"}else{k},default:[])
  let has(x)=x not in (none,"",[],(),[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let named=not meta.is_blind
  let mode=g("document_part",d:"main")
  let kind=g("article_type",d:"original")
  let inline=g("figure_placement",d:"end")=="inline"
  set document(title:if has(meta.title){meta.title}else{"Manuscript"},author:authors.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,hyphenate:false,top-edge:.85em,bottom-edge:-.15em,lang:"en")
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure(supplement:[TABLE])
  show figure.where(kind:image):set figure(supplement:[FIGURE])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none},inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt)
  let sec(k,label,allow:true)=if allow and has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,text(size:14pt,weight:"bold",meta.title))}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let titlepage()={
    title()
    if authors.len()>0{
      block(width:100%,authors.map(x=>[#x.name#if has(marks(x)){super(marks(x))}]).join(", "))
      for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u.name])}
      for x in authors{
        if has(x.at("present_address",default:"")){block([#x.name — Present address: #x.present_address])}
        if has(x.at("note",default:"")){block([#x.name — #x.note])}
      }
      if authors.any(x=>x.at("equal_contribution",default:false)){block([Equal contribution: #authors.filter(x=>x.at("equal_contribution",default:false)).map(x=>x.name).join(", ")])}
      for x in authors.filter(x=>x.at("corresponding",default:false)){block([Correspondence: #x.name#if has(x.at("email",default:"")){[, #x.email]}#if has(x.at("address",default:"")){[, #x.address]}])}
      if has(g("correspondence")){block([Corresponding author contact: #g("correspondence")])}
      let first=authors.first()
      block([First author: #first.name#if has(first.at("email",default:"")){[, #first.email]}#if has(first.at("address",default:"")){[, #first.address]}])
      if has(g("first_author_contact")){block([First author contact: #g("first_author_contact")])}
      if has(g("first_author_training")){block([First author training status: #g("first_author_training")])}
    }
    if named{sec("disclaimer",[Disclaimer]);sec("funding",[Financial support])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if has(g("running_title")){v(1fr);block([Running title: #g("running_title")])}
  }
  let abstract()={
    let ap=((s("abstract-rationale"),none),(s("abstract-methods"),[Methods]),(s("abstract-results"),[Results]),(s("abstract-conclusions"),[Conclusion]))
    if has(s("abstract")) or ap.any(x=>has(x.first())) or has(s("trial-registration")){
      if kind=="letter" and mode=="main"{block([An abstract is not included in letters to the editor. It is retained in the complete proof.])}
      else{
        heading(numbering:none)[Abstract]
        s("abstract")
        for (content,label) in ap{if has(content){block(width:100%,[#if label!=none{strong(label);[: ]}#content])}}
        if has(s("trial-registration")){block([#strong[Trial registration:] #s("trial-registration")])}
      }
    }
    if meta.keywords_list.len()>0{block([#strong[Key words:] #meta.keywords_list.join("; ")])}
  }
  let prose(c)=if c.func() in (list.item,enum.item){parbreak();prose(c.body);parbreak()}else if c.func() in (list,enum){c.children.map(x=>prose(x.body)).join(parbreak())}else if c.func()==[a #emph[b]].func(){c.children.map(prose).join()}else{c}
  let body()={
    let flow=prose(s("body"))
    let pieces=flow.at("children",default:(flow,))
    let at=pieces.position(h=>h.func()==heading and h.depth==1 and h.body in ([Methods],[Materials and Methods],[Materials and methods],[Material and Methods]))
    let cut=if at==none{pieces.len()}else{range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)}
    let split=if cut==none{pieces.len()}else{cut}
    pieces.slice(0,split).join()
    if has(s("ethics-statement")){block([#strong[Ethics approval:] #s("ethics-statement")])}
    if has(s("consent")){block([#strong[Consent:] #s("consent")])}
    pieces.slice(split).join()
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:12pt)}else{s("bib_manual")}
  }
  let disclosure()={
    if has(s("funding")) or has(s("competing-interests")) or (named and g("conflict_status")=="none"){
      heading(numbering:none)[Disclosure]
      if has(s("funding")){block(s("funding"))}
      if has(s("competing-interests")){s("competing-interests")}else if named and g("conflict_status")=="none"{[No potential conflict of interest relevant to this article was reported.]}
    }
  }
  let keypoints()={
    let ks=(("question",[QUESTION]),("pertinent-findings",[PERTINENT FINDINGS]),("implications-patient-care",[IMPLICATIONS FOR PATIENT CARE]))
    if ks.any(x=>has(s(x.first()))){
      heading(numbering:none)[KEY POINTS]
      for (k,label) in ks{if has(s(k)){block([#strong(label): #s(k)])}}
    }
  }
  let graphical()=if has(s("graphical-abstract")){
    heading(numbering:none)[Graphical Abstract]
    set figure(numbering:none)
    s("graphical-abstract")
  }
  let supplement()={
    sec("supplementary",[Supplemental Data])
    sec("appendix",[Appendix])
  }
  let source-art(content, main:false, tables:true, figures:true) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if (f.kind==table and not tables) or (f.kind==image and not figures){f;return}
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if main{block(width:100%,above:6pt,below:6pt,if n==none{[See the item at the end of this manuscript.]}else{[#f.supplement #n is at the end of this manuscript.]})}
      }
    }
    show table:t=>if not tables{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>#if main{block(above:6pt,below:6pt,[See the unnumbered table at the end of this manuscript.])}])}
    if main{content}else{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let sym(n)=("*","†","‡","§","ǁ","¶","#","**").at(n - 1,default:str(n))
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
  let separate-art(kind, legends:false, items:none, with-captions:false)=context {
    let items=if items==none{query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)}else{items}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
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
        if with-captions{captions;if x.note!=none{block(x.note)};x.footnotes}
      }
      if kind==table and x.note!=none{block(x.note)}
      if kind==table or legends{x.footnotes}
    }
  }
  if mode in ("figures","tables"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(body())
    source-art(s("figures"))
    source-art(s("tables"))
    separate-art(if mode=="figures"{image}else{table},with-captions:true)
    return
  }
  if mode=="title-page"{titlepage();return}
  if mode=="graphical-abstract"{graphical();return}
  if mode=="cover"{sec("cover-letter",[Cover letter],allow:named);return}
  if mode=="response"{sec("reviewer-response",[Response to reviewers],allow:named);return}
  if mode=="supplement"{supplement();return}
  let front=authors.len()>0 or has(g("running_title")) or has(g("word_count")) or (named and (has(s("funding")) or has(s("disclaimer"))))
  if front{titlepage();if has(s("abstract")) or has(s("abstract-rationale")) or has(s("body")){pagebreak(weak:true)}}else{title()}
  abstract()
  if has(s("body")){
    if has(s("abstract")) or has(s("abstract-rationale")){pagebreak(weak:true)}
    source-art(body(),main:true,figures:not inline)
  }else{body()}
  source-art(s("figures"),main:true,figures:not inline)
  source-art(s("tables"),main:true,figures:not inline)
  disclosure()
  sec("disclaimer",[Disclaimer],allow:named)
  sec("acknowledgements",[Acknowledgments],allow:named)
  sec("author-contributions",[Author contributions],allow:named)
  keypoints()
  if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);bib()}
  if not inline{context if query(<export-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figures and legends];separate-art(image,with-captions:true)}}
  sec("figure-legends",[Figure legends])
  context if query(<export-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none)[Tables];separate-art(table)}
  if has(s("graphical-abstract")){pagebreak(weak:true);graphical()}
  if mode=="complete"{supplement();sec("cover-letter",[Cover letter],allow:named);sec("reviewer-response",[Response to reviewers],allow:named)}
  else if has(s("supplementary")) or has(s("appendix")){block([Supplemental data are supplied separately.])}
}

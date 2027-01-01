#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("funding","competing-interests","data-availability","code-availability","ethics","consent-participate","consent-publication","ai-declaration") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let corresponding=a.find(x=>x.at("corresponding",default:false))
  if corresponding==none{corresponding=a.find(x=>has(x.at("email",default:"")))}
  set document(title: meta.title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("1",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:0pt,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x==corresponding{[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:10pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x==corresponding {super("*")}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:10pt,[#super(numbering("1",i+1)) #u.name]))}
    }
    if not meta.is_blind{for x in author-notes{block(width:100%,[#x.name: #x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}}
    contact()
  }
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:center)
  set text(font:("Calibri","Carlito")+latin-sans,size:10pt,top-edge:.85em,bottom-edge:-.15em,hyphenate:false)
  set par(leading:4.04pt,spacing:4.04pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading.where(level:1):set align(left)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:4.04pt,below:0pt,sticky:true)
  show heading.where(level:2):set text(size:11pt,weight:"bold",style:"normal")
  show heading.where(level:3):set text(size:10pt,weight:"bold",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular",style:"normal")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption: set par(first-line-indent:0pt,leading:4.04pt,spacing:4.04pt,justify:false)
  show figure.caption: set text(size:10pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table:set text(size:10pt)
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show table.cell: set par(leading:4.04pt,spacing:4.04pt,first-line-indent:0pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4.04pt)
  set table(inset:(x:4pt,y:4pt))
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<afs-inline-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=numbering("a",n)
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
    }else{oni-figure-layout(p);}
  })
  let separate-art(kind, artwork:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for x in items{
      let caption=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n.]) #if x.title!=none{x.title}]}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if kind==table{table-body(x.body)}else{align(center,x.body)}
      if kind==image and caption!=none and not artwork{block(width:100%,above:6pt,caption)}
      if artwork and x.n!=none{block(width:100%,above:6pt,[#x.supplement #x.n])}
      if not artwork and x.translated!=none{block(x.translated)}
      if not artwork and x.note!=none{block(x.note)}
      if not artwork{x.footnotes}
    }
  }
  let appendix()={
    if has(s("appendix")) or has(s("supplementary")){
      counter(heading).update(0)
      {
        set heading(numbering:"A.1",supplement:[Appendix])
        show heading.where(level:1):h=>block(width:100%,above:4pt,below:0pt,sticky:true,strong([Appendix #context numbering("A",counter(heading).get().first())#if h.body!=[Appendix]{[. #h.body]}]))
        show figure.where(kind:table):set figure(supplement:[Appendix Table])
        show figure.where(kind:image):set figure(supplement:[Appendix Fig.])
        if has(s("appendix")){
          let ap=s("appendix");let pieces=ap.at("children",default:(ap,))
          if not pieces.any(h=>h.func()==heading and h.depth==1){heading(level:1,[Appendix])}
          ap
        }
        if has(s("supplementary")){heading(level:1,[Additional supporting material]);s("supplementary")}
      }
    }
  }
  let part=g("document_part",d:"main")
  let abstract()={
    let labels=(("abstract-context",[Context]),("abstract-aims",[Aims]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
    if has(s("impact-statement")){sec("impact-statement",[Impact statement])}
    if has(s("abstract")) or labels.any(k=>has(s(k.first()))){
      heading(numbering:none,outlined:false,[Abstract]);s("abstract")
      for (k,l) in labels{if has(s(k)){block([*#l:* #s(k)])}}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let decls=(
    ("acknowledgements",[Acknowledgements]),("ai-declaration",[Use of AI tools during the preparation of the manuscript]),
    ("author-contributions",[Author contributions]),("data-availability",[Data availability statement]),
    ("code-availability",[Code availability]),("competing-interests",[Declaration of interests]),
    ("ethics",[Ethics and consents]),("funding",[Funding statement]),("preprint",[Reference to preprint servers]),
    ("themed-collection",[Themed collection]),("consent-participate",[Consent to participate]),("consent-publication",[Consent for publication]),
  )
  let title-page()={
    set text(size:11pt)
    set par(leading:4.44pt,spacing:4.44pt)
    author-front();abstract()
    if not meta.is_blind or decls.any(k=>has(s(k.first()))){
      heading(numbering:none,outlined:false,[Declarations])
      for (k,l) in decls{
        if not meta.is_blind or has(s(k)){
          heading(level:2,numbering:none,outlined:false,l)
          if has(s(k)){s(k)}
          else if g("not_applicable_declarations",d:false) and k not in ("author-contributions","data-availability","competing-interests","funding","consent-publication"){[Not applicable]}
        }
      }
    }
  }
  if part=="title-page"{title-page();return}
  if part=="cover-letter"{if not meta.is_blind{author-front();sec("cover-letter",[Cover letter])};return}
  if part in ("figures","tables"){
    for c in (s("body"),s("tables"),s("figures"),appendix()){source-art(c)}
    separate-art(if part=="tables"{table}else{image},artwork:part=="figures");return
  }
  if part=="complete" and (not meta.is_blind or decls.any(k=>has(s(k.first())))){title-page();pagebreak(weak:true)}
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:6pt) if g("line_numbers",d:true)
  {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:v.body,title:v.title,note:v.note,translated:v.translated,footnotes:v.footnotes))<export-art>])
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])}
    author-front();abstract()
    let counts=(("word_count","Words"),("figure_count","Figures"),("table_count","Tables")).filter(x=>has(g(x.first())))
    if counts.len()>0{block(counts.map(x=>[#x.last(): #g(x.first())]).join([; ]))}
    {
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<afs-inline-note>]);[ (#f.body)]}
      s("body")
      s("tables");s("figures")
      bib([Reference list],10pt,4.04pt)
      appendix()
    }
  }
  separate-art(table)
  separate-art(image)
  if part=="complete" and not meta.is_blind{sec("cover-letter",[Cover letter])}
  if part=="main" and not meta.is_blind{
    if decls.any(k=>has(s(k.first()))){block([Declarations are supplied on the separate title page.])}
    if has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
}

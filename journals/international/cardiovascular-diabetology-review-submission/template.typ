#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_mode",d:"review-copy")
  let size=12pt
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:size,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:18pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:22pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,c))
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)")
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:false)
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  let notes-of(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else{c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  let table-notes(body,note:none)={
    let notes=notes-of(body)
    {
      counter("cd-table-notes").update(0)
      show footnote:f=>{
        counter("cd-table-notes").step()
        context{[#super(numbering("a",counter("cd-table-notes").get().first()))#metadata(f.location())<cd-note>]}
      }
      body
    }
    if notes.len()>0{counter(footnote).update(n=>calc.max(0,n - notes.len()))}
    if note!=none{block(above:5pt,note)}
    for (i,n) in notes.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #n])}
  }
  show footnote.entry:e=>context if not query(<cd-note>).any(m=>m.value==e.note.location()){e}
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words;p.captions;table-notes(p.body,note:p.note);p.translated;p.footnotes
  }else{oni-figure-layout(p)})
  let sec(label,k)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let field(label,k)=if has(g(k)){block([#strong(label): #g(k)])}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title))}
  let identity()=if named and authors.len()>0{
    block(width:100%,below:6pt,sticky:true,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join(", "))
    for (i,u) in affs.enumerate(){block([#super(str(i+1)) #u])}
    let equal=authors.filter(a=>a.at("equal_contribution",default:false))
    if equal.len()>0{block([#equal.map(a=>a.name).join(", ",last:" and ") contributed equally.])}
    for a in authors{
      for (label,v) in (([Email],a.at("email",default:"")),([ORCID],a.at("orcid",default:"")),([Present address],a.at("present_address",default:"")),([Address],a.at("address",default:""))){
        if has(v){block([#a.name, #label: #v])}
      }
    }
    field([Correspondence address],"correspondence_address")
    if has(s("correspondence")){s("correspondence")}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:16pt)}else{s("bib_manual")}
  }
  let supplemental()=if has(s("appendix")){
    heading(numbering:none,[Supplementary material])
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  if mode=="cover-letter"{title();identity();if named{sec([Cover letter],"cover-letter")};return}
  if mode=="supplement"{title();supplemental();if has(s("appendix")){refs()};return}
  title()
  identity()
  if named{field([Short title],"short_title");field([Text word count],"word_count");field([Abstract word count],"abstract_word_count")}
  sec([Abstract],"abstract")
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  if has(s("graphical-abstract")){
    heading(numbering:none)[Graphical abstract]
    {set figure(numbering:none,supplement:none);s("graphical-abstract")}
    counter(figure.where(kind:image)).update(0)
  }
  let questions=(("insights-known",[What is currently known about this topic?]),("insights-question",[What is the key research question?]),("insights-new",[What is new?]),("insights-practice",[How might this study influence clinical practice?]))
  if questions.any(q=>has(s(q.first()))){
    heading(numbering:none)[Research insights]
    for (k,label) in questions{if has(s(k)){heading(level:2,numbering:none,label);s(k);parbreak()}}
  }
  if has(s("body")){s("body");parbreak()}
  sec([Conclusions],"conclusions")
  sec([Abbreviations],"abbreviations")
  let decls=(("ethics","Ethics approval and consent to participate",false),("consent-publication","Consent for publication",false),("data-availability","Availability of data and materials",false),("competing-interests","Competing interests",true),("funding","Funding",true),("author-contributions","Authors’ contributions",true),("acknowledgements","Acknowledgements",true),("authors-information","Authors’ information",true))
  let na=str(g("not_applicable_declarations")).split(regex("\s*;\s*"))
  let active=decls.filter(item=>{
    let (k,label,private)=item
    let key=if named{k}else{"anonymous-"+k}
    (named and (k!="authors-information" or has(s(key)))) or (not named and (not private or (k=="competing-interests" and has(s(key)))))
  })
  if active.len()>0{heading(numbering:none)[Declarations]}
  for (k,label,private) in active{
    let key=if named{k}else{"anonymous-"+k}
    heading(level:2,numbering:none,label)
    if has(s(key)){s(key)}else if k in na or label in na{[Not applicable]}
    parbreak()
  }
  refs()
  sec([Figure legends],"figure-legends")
  sec([Tables],"tables")
  sec([Figures],"figures")
  if mode=="review-copy"{supplemental();if named{sec([Cover letter],"cover-letter")}}
  else{
    if has(s("appendix")){block([Supplementary material is supplied separately.])}
    if named and has(s("cover-letter")){block([A cover letter accompanies this manuscript separately.])}
  }
}

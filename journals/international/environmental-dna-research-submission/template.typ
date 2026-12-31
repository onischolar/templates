#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affiliations=authors.map(units).flatten().dedup()
  let corresponding=authors.find(a=>a.at("corresponding",default:false))
  if corresponding==none{corresponding=authors.find(a=>has(a.at("email",default:"")))}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true) and mode in ("main","revision","preview")
  show figure:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",size:11pt)
  show heading.where(level:5):set text(weight:"regular",style:"italic",size:11pt)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:none,inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let section(k,title)=if has(s(k)){
    let c=s(k)
    let nd=c.at("children",default:(c,))
    if not nd.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(numbering:none,title)}
    c
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:18pt,weight:"bold",meta.title))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  let title-details()={
    if authors.len()>0{
      block(width:100%,below:8pt,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affiliations.position(x=>x==u)+1)).join(","))}#if corresponding!=none and a.name==corresponding.name{super("*")}]).join(", "))
      for (i,u) in affiliations.enumerate(){block(width:100%,below:4pt,[#super(str(i+1)) #u])}
      for a in authors{
        if has(a.at("email",default:"")) or has(a.at("orcid",default:"")){
          block(width:100%,below:3pt,[#a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}#if has(a.at("orcid",default:"")){[, ORCID: #link(if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid},a.orcid)]}])
        }
      }
      if corresponding!=none{[*Corresponding author:* #corresponding.name];parbreak()}
      for a in authors{if has(a.at("present_address",default:"")){block([#a.name — Present address: #a.present_address])}}
    }
    if has(g("short_title")){[*Running title:* #g("short_title")];parbreak()}
    if mode=="title" and meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    section("correspondence",[Correspondence])
    section("telephone",[Telephone])
    section("permissions",[Permissions])
    section("present-addresses",[Present addresses])
    if has(s("acknowledgements")) or has(s("funding")){heading(numbering:none)[Acknowledgments];s("acknowledgements");if has(s("funding")){parbreak();s("funding")}}
    section("author-contributions",[Author contributions])
    section("competing-interests",[Conflict of interest])
    if mode in ("title","preview"){section("data-availability",[Data archiving statement])}
    section("ethics-statement",[Ethics statement])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[Literature cited]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:14.3pt,hanging-indent:1.5em)}
    else{s("bib_manual")}
  }
  let has-si=has(s("supporting-information")) or has(s("supplementary"))
  let supplement()={
    heading(numbering:none)[Supporting information]
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    {
      show figure.where(kind:image):set figure(numbering:"S1")
      show figure.where(kind:table):set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      s("supporting-information")
      s("supplementary")
    }
  }
  let appendix() = if has(s("appendix")) { context {
    let saved = (counter(heading), counter(figure.where(kind: table)), counter(figure.where(kind: image)), counter(math.equation)).map(c => (c,c.get()))
    let ap = s("appendix")
    let parts = ap.fields().at("children", default: (ap,))
    let starts = range(parts.len()).filter(i => parts.at(i).func() == heading and parts.at(i).at("depth", default: 1) == 1)
    for i in range(calc.max(1, starts.len())) {
      let letter = numbering("A", i + 1)
      let start = if i == 0 {0} else {starts.at(i)}
      let stop = starts.at(i + 1, default: parts.len())
      counter(heading).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement: [Appendix], numbering: (..n) => if n.pos().len() == 1 {letter} else {letter + "." + n.pos().slice(1).map(str).join(".")})
        show heading.where(level: 1): h => block(width: 100%, above: 16pt, below: 8pt, sticky: true, strong([Appendix #letter#if h.body != [Appendix] { [: #h.body] }]))
        show figure.where(kind: table): set figure(numbering: n => numbering("A.1", i + 1, n))
        show figure.where(kind: image): set figure(numbering: n => numbering("A.1", i + 1, n))
        set math.equation(numbering: n => [(#numbering("A.1", i + 1, n))])
        if starts.len() == 0 {heading(level: 1)[Appendix]}
        parts.slice(start, stop).join()
      }
    }
    for (c,n) in saved { c.update(n) }
  } }
  
  
  if mode=="title"{title();if named{title-details()};return}
  if mode=="supplement"{title();supplement();refs();return}
  if mode=="appendix"{title();appendix();refs();return}
  if mode=="cover-letter"{title();if named{if corresponding!=none{block([#corresponding.name — #corresponding.at("email",default:"")])};section("cover-letter",[Cover letter])};return}
  if mode=="graphical-abstract"{set page(numbering:none);s("graphical-abstract");return}
  
  title()
  if named{title-details();if mode=="preview"{pagebreak(weak:true);title()}}
  
  section("abstract",[Abstract])
  let keywords=meta.keywords_list
  if keywords.len()>0{block(width:100%,above:4pt,below:8pt,[*Keywords:* #keywords.join(", ")])}
  
  s("body")
  
  section("ai-declaration",[Declaration of AI use])
  
  if named{section("data-availability",[Data archiving statement])}else if has(s("data-availability-blind")){section("data-availability-blind",[Data archiving statement])}else if has(g("anonymous_data_availability")){heading(numbering:none)[Data archiving statement];g("anonymous_data_availability");parbreak()}
  section("supporting-note",[Supporting information])
  if mode in ("main","revision") and has-si{notice([Supporting information is supplied separately.])}
  refs()
  if mode in ("main","revision") and has(s("appendix")){notice([Appendices are supplied separately.])}
  section("tables",[Tables])
  section("figure-legends",[Figure legends])
  section("figures",[Figures])
  if mode in ("main","revision"){
    if has(s("graphical-abstract")){notice([The graphical abstract is supplied separately.])}
    if named and has(s("cover-letter")){notice([The cover letter is supplied separately.])}
  }
  if mode=="preview"{
    
    if has(s("appendix")){pagebreak(weak:true);appendix()}
    if has-si{pagebreak(weak:true);supplement()}
    if has(s("graphical-abstract")){pagebreak(weak:true);section("graphical-abstract",[Graphical abstract])}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}
  }
}

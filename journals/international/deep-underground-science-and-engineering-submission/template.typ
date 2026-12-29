#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let mode=g("document_part",d:"main")
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:14pt,below:8pt,sticky:true)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let safe-data=if named{s("data-availability")}else{s("data-availability-blind")}
  let safe-ai=if named{s("ai-declaration")}else{s("ai-declaration-blind")}
  let title()=if has(meta.title){block(width:100%,below:12pt,align(center,text(size:14pt,weight:"bold",meta.title)))}
  let author-names()=if named{
    for (i,a) in authors.enumerate(){
      if i>0{[, ]}
      a.name
      if a.at("corresponding",default:false){super("*")}
    }
  }
  let details()=if named{
    for a in authors{
      block(strong(a.name))
      let u=a.at("affiliation_list",default:()).map(x=>if has(x.at("name_en",default:"")){x.name_en}else{x.at("name",default:"")}).filter(has).dedup()
      if u.len()>0{block(u.join("; "))}
      for (label,k) in (("Address","address"),("Email","email"),("Present address","present_address"),("ORCID","orcid"),("Author note","note")){
        let val=a.at(k,default:"")
        if has(val) and val not in u{block([#label: #val])}
      }
    }
    section("author-note",[Author Note])
    section("contact-details",[Contact Details])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:1em)}else{s("bib_manual")}
  }
  let declarations=(
    ("cover-letter",[Cover Letter],s("cover-letter"),named),
    ("conflicts",[Conflicts of Interest],s("competing-interests"),named),
    ("highlights",[Highlights],s("highlights"),true),
    ("permissions",[Permissions],s("permissions"),named),
    ("data-availability",[Data Availability Statement],safe-data,true),
  )
  let graphical()={
    title()
    if named and authors.len()>0{align(center,author-names())}
    if has(s("graphical-abstract-summary")){s("graphical-abstract-summary")}
    if has(s("graphical-abstract")){
      show image:set image(width:50mm,height:60mm,fit:"contain")
      show figure:f=>f.body
      align(center,s("graphical-abstract"))
    }
  }
  if mode=="graphical-abstract"{graphical();return}
  if mode not in ("main","preview"){
    title()
    for (key,label,value,enabled) in declarations{
      if mode==key and enabled and has(value){heading(numbering:none,label);value}
    }
    return
  }
  set par.line(numbering:if g("line_numbers",d:true){"1"}else{none},numbering-scope:"document",number-align:left,number-clearance:8pt)
  show table:set par.line(numbering:none)
  show figure.caption:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  title()
  if named and authors.len()>0{details()}
  if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract")}
  if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
  s("body")
  s("tables")
  s("figures")
  if has(s("appendix")){
    let a=s("appendix")
    let nodes=if a.has("children"){a.children}else{(a,)}
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{
        let n=counter(heading).at(h.location())
        block(width:100%,above:14pt,below:8pt,sticky:true,[Appendix #numbering("A",n.first()). #h.body])
      }
      let groups=()
      let current=()
      for n in nodes{
        if n.func()==heading and n.depth==1 and current.len()>0{groups.push(current);current=()}
        current.push(n)
      }
      if current.len()>0{groups.push(current)}
      let index=0
      for group in groups{
        if group.first().func()==heading and group.first().depth==1{index+=1}
        let letter=numbering("A",calc.max(1,index))
        counter(math.equation).update(0)
        {
          set math.equation(numbering:i=>[(#letter#i)])
          group.join()
        }
      }
    }
  }
  section("supplementary",[Supporting Information])
  if named{
    section("acknowledgements",[Acknowledgments])
    section("funding",[Funding])
    section("author-contributions",[Author Contributions])
  }
  if has(safe-ai){heading(numbering:none)[AI Use Disclosure];safe-ai}
  refs()
  context{
    let figs=query(figure.where(kind:image)).filter(f=>f.caption!=none)
    if figs.len()>0 or has(s("figure-legends")){
      heading(numbering:none)[Figure Legends]
      for f in figs{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        let caption=if p==none{f.caption.body}else{p.title}
        if has(caption){
          block(width:100%,[#f.supplement#if n!=none{[ #n.] } #caption])
        }
      }
      if has(s("figure-legends")){s("figure-legends")}
    }
  }
  if named{section("biography",[Corresponding Author Biography])}
  if mode=="preview"{
    for (key,label,value,enabled) in declarations{
      if enabled and has(value){pagebreak(weak:true);heading(numbering:none,label);value}
    }
    if has(s("graphical-abstract")) or has(s("graphical-abstract-summary")){pagebreak(weak:true);heading(numbering:none)[Graphical TOC];graphical()}
  }else{
    for (key,label,value,enabled) in declarations{
      if enabled and has(value){block(text(style:"italic")[#label #if key in ("highlights","permissions"){[are]}else{[is]} supplied separately.])}
    }
    if has(s("graphical-abstract")) or has(s("graphical-abstract-summary")){block(text(style:"italic")[Graphical TOC is supplied separately.])}
  }
}

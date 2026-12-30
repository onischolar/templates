#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  show: oni-figures
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let units(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  let font=latin-serif
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:font,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:7pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:11pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:10pt,sticky:true)
  show heading.where(level:1):set text(size:14pt,weight:"bold",style:"normal")
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"normal")
  show heading.where(level:4):set text(weight:"bold",style:"normal")
  show heading.where(level:5):set heading(numbering:none)
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Figure])
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2.9pt,spacing:3pt)
  show figure.caption:it=>context{
    let body=[#if it.numbering!=none{strong[#it.supplement #it.counter.display(it.numbering).];h(.35em)}#it.body]
    block(width:100%,sticky:it.position==top,layout(size=>if measure(body).width<=size.width{align(center,body)}else{body}))
  }
  show table:set text(size:9pt)
  show table.cell:set par(leading:2.2pt,spacing:2pt,first-line-indent:0pt)
  set table(inset:(x:3pt,y:3pt))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2.2pt,spacing:3pt,first-line-indent:0pt)
  let section(title,v)=if has(v){heading(numbering:none,title);v}
  let decl(title,v)=block(width:100%,above:12pt,below:3pt,text(size:10pt,[#strong(title): #v]))
  let safe(p,q)=if named{s(p)}else{s(q)}
  let references()={
    if has(s("bibliography")){section([References],render-bib(s("bibliography"),size:10pt,leading:2.9pt,entry-spacing:2pt))}
    else if has(s("bib_manual")){section([References],s("bib_manual"))}
  }
  let separate(title,v)={
    set par(first-line-indent:0pt,justify:false)
    heading(numbering:none,title)
    if meta.title!=""{block(strong(meta.title))}
    if named and authors.len()>0{block(authors.map(a=>a.name).join(", "))}
    if has(v){v}
  }
  let support()={
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    section([Supplementary Materials],s("supplementary"))
  }
  if mode=="cover-letter"{separate([Cover letter],if named{s("cover-letter")}else{none});return}
  if mode=="highlights"{separate([Highlights],s("highlights"));return}
  if mode=="reviewers"{separate([Suggested reviewers],if named{s("reviewer-suggestions")}else{none});return}
  if mode=="supplement"{support();references();return}
  {
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    block(text(size:9pt,weight:"bold",if g("article_type",d:"research")=="review"{[Review]}else{[Article]}))
    v(12pt)
    block(sticky:true,text(size:16pt,weight:"bold",meta.title))
    if named and authors.len()>0{
      v(12pt)
      block(sticky:true,text(size:11pt,weight:"bold",authors.map(a=>{
        let marks=units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(",")
        let sig=marks+(if a.at("corresponding",default:false){"*"}else{""})+(if a.at("equal_contribution",default:false){"#"}else{""})
        [#a.name#if sig!=""{super(sig)}]
      }).join(", ",last:" and ")))
      v(10pt)
      for (i,u) in all-units.enumerate(){block(text(size:9pt,[#super(str(i+1))#u]))}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        block(text(size:9pt,[*Corresponding Author:* #a.name #if has(a.at("email",default:"")){[. Email: #link("mailto:"+a.email,a.email)]}]))
      }
      if authors.any(a=>a.at("equal_contribution",default:false)){block(text(size:9pt,[#super("#") These authors contributed equally to this work.]))}
      for a in authors{
        for (k,label) in (("present_address","Current address"),("address","Postal address"),("note","Author note"),("orcid","ORCID")){
          let v=a.at(k,default:"")
          if has(v) and v not in units(a){block(text(size:9pt,[#a.name — #label: #v]))}
        }
      }
      if has(g("corresponding_phone")){block(text(size:9pt,[Corresponding telephone: #g("corresponding_phone")]))}
      for k in ("title-note","author-note","present-address"){if has(s(k)){block(text(size:9pt,s(k)))}}
    }
    v(10pt)
  }
  {
    set text(size:12pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:7pt)
    if has(s("abstract")){block([*Abstract:* #s("abstract")])}
    if meta.keywords_list.len()>0{block(above:10pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  v(12pt)
  slots.body
  s("tables");s("figures")
  if has(s("supplementary")){decl([Supplementary material],[Supplementary material is supplied separately.])}
  if named{
    if has(s("credit")) or has(s("author-contributions")){decl([Author contributions],[#s("credit") #s("author-contributions")])}
    if has(s("funding")){decl([Funding],s("funding"))}
    if has(s("acknowledgements")){heading(numbering:none)[Acknowledgements];s("acknowledgements")}
  }
  let data=safe("data-availability","data-availability-blind")
  let eth=safe("ethics","ethics-blind")
  let conflict=safe("competing-interests","competing-interests-blind")
  heading(numbering:none)[Data Availability Statement]
  if has(data){data}
  if has(eth){decl([Ethics approval],eth)}
  if has(safe("consent","consent-blind")){decl([Informed consent],safe("consent","consent-blind"))}
  if has(conflict){decl([Conflict of interest],conflict)}
  if has(safe("ai-declaration","ai-declaration-blind")){decl([AI use statement],safe("ai-declaration","ai-declaration-blind"))}
  if has(s("appendix")){
    let d=s("appendix")
    let items=if d.func()==[].func(){d.children}else{(d,)}
    let a=0
    counter(heading).update(0)
    set heading(numbering:(..args)=>{let n=args.pos();if n.len()==1{[Appendix #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    for p in items{
      if p.func()==heading and p.depth==1{a+=1;counter(math.equation).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);p}
      else{
        let i=calc.max(a,1)
        set figure(numbering:n=>numbering("A1",i,n))
        set math.equation(numbering:n=>[(#numbering("A1",i,n))])
        p
      }
    }
  }
  references()
  if mode=="complete" and has(s("supplementary")){pagebreak(weak:true);support()}
  if mode=="complete"{
    if has(s("highlights")){pagebreak(weak:true);separate([Highlights],s("highlights"))}
    if named and has(s("cover-letter")){pagebreak(weak:true);separate([Cover letter],s("cover-letter"))}
    if named and has(s("reviewer-suggestions")){pagebreak(weak:true);separate([Suggested reviewers],s("reviewer-suggestions"))}
  }else{
    if has(s("highlights")){block(emph[Highlights are supplied separately.])}
    if named and has(s("cover-letter")){block(emph[Cover letter is supplied separately.])}
    if named and has(s("reviewer-suggestions")){block(emph[Suggested reviewers are supplied separately.])}
  }
}

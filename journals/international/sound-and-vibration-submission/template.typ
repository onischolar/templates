#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults.with(continued:(none,[(Continued)],[(Continued)]),repeat-caption:true)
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
  set page(paper:"a4",margin:(top:24mm,bottom:20mm,x:12.7mm),numbering:"1",number-align:bottom+center)
  set text(font:font,size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.75cm,all:true),justify:true,leading:3.55pt,spacing:10pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:11pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:10pt,sticky:true)
  show heading.where(level:1):set text(size:13pt,weight:"bold",style:"normal")
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"normal")
  show heading.where(level:4):set text(weight:"bold",style:"normal")
  show heading.where(level:5):set heading(numbering:none)
  let shared-kinds=("theorem","lemma","proposition","corollary")
  let theorem-num(n)=context str(calc.max(1,shared-kinds.map(k=>counter(figure.where(kind:k)).get().first()).sum()))
  show figure.where(kind:"theorem"):set figure(numbering:theorem-num)
  show figure.where(kind:"lemma"):set figure(numbering:theorem-num)
  show figure.where(kind:"proposition"):set figure(numbering:theorem-num)
  show figure.where(kind:"corollary"):set figure(numbering:theorem-num)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==figure and e.kind in shared-kinds and e.numbering!=none and r.supplement==auto{
      let n=shared-kinds.map(k=>counter(figure.where(kind:k)).at(e.location()).first()).sum()
      link(r.target,[#e.supplement #n])
    }else{r}
  }
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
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
  show footnote.entry: it=>context {
    if not query(<sv-table-note>).any(m=>m.value.loc==it.note.location()){it}
  }
  let table-with-notes(body,id,note:none)={
    counter("sv-table-note").update(0)
    context {
      {
        show footnote:f=>{
          counter("sv-table-note").step()
          context{
            let mark=numbering("a",counter("sv-table-note").get().first())
            [#super(mark)#metadata((id:id,mark:mark,loc:f.location(),body:f.body))<sv-table-note>]
          }
        }
        body
      }
      if note!=none{block(note)}
      for item in query(<sv-table-note>).filter(m=>m.value.id==id){block(width:100%,above:4pt,text(size:9pt,[#super(item.value.mark) #item.value.body]))}
    }
  }
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none{return f}
    let body=table-with-notes(p.body,f.location(),note:p.note)
    let whole=block({set par(first-line-indent:0pt); oni-figure-layout((..p,body:body,note:none,footnotes:none))})
    if f.placement==none{whole}else{place(f.placement,scope:f.scope,float:true,whole)}
  }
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
  if mode=="cover-letter"{separate([Cover Letter],if named{s("cover-letter")}else{none});return}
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
      for k in ("title-note","author-note","present-address"){if has(s(k)){block(text(size:9pt,s(k)))}}
    }
    v(10pt)
  }
  {
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:2.91pt,spacing:3pt)
    if has(s("abstract")){block([*Abstract:* #s("abstract")])}
    if meta.keywords_list.len()>0{block(above:10pt,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  v(12pt)
  slots.body
  if has(s("supplementary-description")) or has(s("supplementary")){decl([Supplementary materials],[#s("supplementary-description") #if has(s("supplementary")){[Supplementary information is supplied separately.] }])}
  if named{
    if (g("article_type",d:"research")=="research" and authors.len()>1) or has(s("credit")) or has(s("author-contributions")){decl([Author contributions],[#s("credit") #s("author-contributions")])}
    if has(s("funding")){decl([Funding],s("funding"))}
    if has(s("acknowledgements")){decl([Acknowledgment],s("acknowledgements"))}
  }
  let data=safe("data-availability","data-availability-blind")
  let eth=safe("ethics","ethics-blind")
  let conflict=safe("competing-interests","competing-interests-blind")
  if has(data){decl([Data availability statement],data)}
  if has(eth){decl([Institutional review board statement],eth)}
  if has(safe("consent","consent-blind")){decl([Informed consent statement],safe("consent","consent-blind"))}
  decl([Conflict of interest],if has(conflict){conflict}else if g("conflicts_none",d:false){[The authors declare no conflict of interest.]}else{[]})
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
    if named and has(s("cover-letter")){pagebreak(weak:true);separate([Cover Letter],s("cover-letter"))}
  }else{
    if named and has(s("cover-letter")){block(emph[Cover letter is supplied separately.])}
  }
}

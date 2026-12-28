#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none or x==""{d}else{x}
  }
  let s(k)=slots.at(k,default:[])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=if names.len()>0{g("author_name",d:names.join(" · "))}else{""}
  let next()=pagebreak(weak:true)
  let blue=rgb("#165976")
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:15mm,bottom:15mm,left:14mm,right:14mm),numbering:none,header:none,footer:none)
  set text(font:latin-sans,lang:"fr",region:"FR",size:11.5pt,fill:blue,top-edge:1em,bottom-edge:0pt)
  set par(leading:3.5pt,spacing:3.5pt,first-line-indent:0pt,justify:false)
  align(right,text(size:14pt,weight:"bold",[Université de Toulouse]))
  v(20pt)
  align(right,text(size:25.8pt,weight:"bold",[Doctorat de#linebreak()l’Université de Toulouse]))
  if g("partner")!=""{parbreak();align(right,[en cotutelle avec #g("partner")])}
  v(42pt)
  line(length:100%,stroke:.5pt+blue)
  v(4pt)
  align(right,text(size:17.6pt,meta.title))
  v(4pt)
  line(length:100%,stroke:.5pt+blue)
  v(8pt)
  align(right,{
    if g("defense_date")!=""{text(size:14.7pt,[Thèse présentée et soutenue, le #g("defense_date") par])}
    if author!=""{parbreak();text(size:24pt,weight:"bold",author)}
  })
  let field(label,value)=if value!=""{
    v(8pt)
    text(size:12pt,weight:"bold",label)
    linebreak()
    value
  }
  field([École doctorale],g("doctoral_school"))
  field([Spécialité],g("discipline"))
  field([Unité de recherche],g("laboratory"))
  if named{
    let supervisors=g("advisor")+(if g("coadvisor")!=""{" et "+g("coadvisor")}else{""})
    field([Thèse dirigée par],supervisors)
    if g("jury")!=""{
      v(8pt)
      text(size:12.3pt,weight:"bold",[Composition du jury])
      for row in g("jury").split("\n").filter(x=>x!=""){
        let a=row.split(" | ")
        par([#a.first()#if a.at(2,default:"")!=""{[, #a.at(2)]}#if a.at(1,default:"")!=""{[, #a.at(1)]}])
      }
    }
    if g("invited")!=""{
      v(12pt)
      text(size:12.3pt,weight:"bold",[Membres invités])
      for row in g("invited").split("\n").filter(x=>x!=""){par(row)}
    }
  }
  next()
  set page(margin:(top:25mm,bottom:25mm,left:25mm,right:25mm),
    numbering:"i",footer:context {
      set text(size:12pt,fill:black)
      align(if calc.odd(counter(page).get().first()){right}else{left},counter(page).display("i"))
    })
  counter(page).update(1)
  set text(font:latin-serif,size:12pt,weight:"regular",fill:black)
  set par(leading:6.8pt,spacing:10pt,first-line-indent:8.8mm,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:24.8pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:6.8pt,sticky:true)
  show heading.where(level:2):set text(size:17.2pt)
  show heading.where(level:2):set block(above:12pt,below:21.7pt,sticky:true)
  show heading.where(level:3):set text(size:14.3pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:2.5pt,spacing:2.5pt,first-line-indent:0pt)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,it))
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Équation])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  let part(t,x,listed:true,owned-heading:false)={
    next()
    let slot-nodes=if x.has("children"){x.children}else{(x,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(numbering:none,outlined:listed,t)
      x
    }
  }
  if named and "dedication" in slots{part([Dédicace],align(right,emph(s("dedication"))),listed:false)}
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"))}
  if "abstract" in slots{part([Résumé],{s("abstract");if meta.keywords.len()>0{parbreak();[Mots clés : #meta.keywords]}})}
  if "abstract-en" in slots{part([Abstract],{set text(lang:"en",region:"GB");s("abstract-en");if g("keywords_en")!=""{parbreak();[Keywords: #g("keywords_en")]}})}
  if "resume-extended" in slots{part([Résumé substantiel],s("resume-extended"))}
  context if query(figure.where(kind:image)).len()>0{part([Table des figures],outline(title:none,target:figure.where(kind:image)))}
  context if query(figure.where(kind:table)).len()>0{part([Liste des tableaux],outline(title:none,target:figure.where(kind:table)))}
  context if query(heading.where(outlined:true)).len()>0{
    part([Table des matières],outline(title:none,depth:4,indent:1em),listed:false)
  }
  next()
  set page(numbering:"1",footer:context {
    set text(size:12pt,fill:black)
    align(if calc.odd(counter(page).get().first()){right}else{left},counter(page).display("1"))
  },header:context {
    let p=here().page()
    let h=query(heading.where(level:1)).filter(x=>x.location().page()<=p)
    if h.len()>0 and h.last().location().page() < p{
      set text(size:11pt)
      set par(first-line-indent:0pt)
      align(right,h.last().body)
      line(length:100%,stroke:.5pt)
    }
  },header-ascent:4mm)
  counter(page).update(1)
  let chapter-prefix=[Chapitre]
  show heading.where(level:1):it=>{
    if it.numbering==none{it}else{
      next()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,above:18pt,below:6.8pt,sticky:true,{
        [#chapter-prefix #counter(heading).display("1")]
        v(20pt)
        it.body
      })
    }
  }
  if "introduction" in slots{part([Introduction],s("introduction"),owned-heading:true)}
  slots.body
  if "conclusion" in slots{part([Conclusion],s("conclusion"))}
  if slots.bibliography not in (none,[],[ ]){part([Bibliographie],render-bib(slots.bibliography,hanging-indent:1em))}
  if "appendix" in slots{
    part([Annexes],{
      let chapter-prefix=[Annexe]
      set heading(numbering:"A.1", supplement: [Annexe])
      counter(heading).update(0)
      show heading.where(level:1):it=>{
        if it.numbering==none{it}else{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          context block(width:100%,above:18pt,below:6.8pt,sticky:true,[Annexe #counter(heading).display("A") — #it.body])
        }
      }
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      s("appendix")
    })
  }
  if "abstract" in slots or "abstract-en" in slots{
    next()
    set page(margin:(top:15mm,bottom:15mm,left:14mm,right:14mm),numbering:none,header:none,footer:none)
    set text(font:latin-sans,size:9.2pt,fill:blue)
    set par(leading:1pt,spacing:3pt,first-line-indent:0pt,justify:false)
    text(size:14pt,weight:"bold",[Université de Toulouse])
    v(20pt)
    if "abstract" in slots{
      [#strong[Titre :] #meta.title]
      parbreak()
      if meta.keywords.len()>0{[#strong[Mots clés :] #meta.keywords];parbreak()}
      [#strong[Résumé :] #s("abstract")]
    }
    if "abstract-en" in slots{
      v(6pt)
      set text(lang:"en",region:"GB")
      if g("title_en")!=""{[#strong[Title :] #g("title_en")];parbreak()}
      if g("keywords_en")!=""{[#strong[Key words :] #g("keywords_en")];parbreak()}
      [#strong[Abstract :] #s("abstract-en")]
    }
    if g("laboratory_address")!=""{parbreak();[#g("laboratory") — #g("laboratory_address")]}
  }
}

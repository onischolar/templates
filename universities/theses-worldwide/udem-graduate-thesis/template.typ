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
  let author=names.join(" · ")
  let doctor=g("degree",d:"doctor")!="master"
  let joint=doctor and g("partner")!=""
  let lead=if g("spacing",d:"onehalf")=="double"{17.3pt}else{10pt}
  let apa-cap=g("caption_style",d:"standard")=="apa"
  let chapter-num=g("chapter_numbers",d:"yes")=="yes"
  let numbered-captions=g("caption_numbering",d:"continuous")=="chapter" and chapter-num
  let next()=pagebreak(weak:true)
  let unit=if named{(g("department"),g("faculty")).filter(x=>x!="").join(", ")}else{""}
  let date=g("deposit_date")
  set document(title:meta.title,author:names)
  set page(paper:"us-letter",margin:25mm,numbering:none,footer:none)
  set text(font:latin-sans,lang:"fr",region:"CA",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:10pt,spacing:10pt,first-line-indent:0pt,justify:false)
  align(center,{
    [Université de Montréal]
    v(1fr)
    meta.title
    if g("subtitle")!=""{parbreak();emph(g("subtitle"))}
    v(1fr)
    if names.len()>0{[Par];parbreak();author}
    v(1fr)
    if unit!=""{unit}
    v(0.5fr)
    if joint{[Thèse réalisée en cotutelle avec #g("partner")];parbreak();[présentée en vue de l’obtention du grade de #g("grade",d:"Ph. D.")]}
    else if doctor{[Thèse présentée en vue de l’obtention du grade de #g("grade",d:"Ph. D.")]}
    else{[Mémoire présenté en vue de l’obtention du grade de #g("grade",d:"M. Sc.")]}
    if g("program")!=""{parbreak();[en #g("program")#if g("option")!=""{[, option #g("option")]}]}
    v(1fr)
    if date!=""{date}
    v(1fr)
    if not joint and names.len()>0{
      [© #author#if g("year")!=""{[, #g("year")]}]
    }
  })
  next()
  if named and (doctor or g("jury_page",d:"yes")=="yes") and (g("jury")!="" or g("advisor")!=""){
    align(center,{
      [Université de Montréal]
      if unit!=""{parbreak();unit}
      line(length:100%,stroke:0.5pt)
      v(13mm)
      emph(if doctor{[Cette thèse intitulée]}else{[Ce mémoire intitulé]})
      v(7mm)
      strong(meta.title)
      if g("subtitle")!=""{parbreak();emph(strong(g("subtitle")))}
      v(5mm)
      emph(if doctor{[Présentée par]}else{[Présenté par]})
      if names.len()>0{parbreak();strong(author)}
      v(13mm)
      emph(if doctor{[A été évaluée par un jury composé des personnes suivantes]}else{[A été évalué par un jury composé des personnes suivantes]})
      v(2mm)
      set par(leading:3pt,spacing:3pt)
      if g("jury")!=""{
        for row in g("jury").split("\n").filter(x=>x!=""){
          let a=row.split(" | ")
          strong(a.first())
          if a.at(2,default:"")!=""{parbreak();a.at(2)}
          else if a.at(1,default:"")!=""{parbreak();a.at(1)}
          v(5pt)
        }
      }else{
        strong(g("advisor"))
        parbreak()
        [Directeur(trice) de recherche]
      }
    })
    next()
  }
  set par(leading:lead,spacing:lead+8pt,justify:true,first-line-indent:0pt)
  set page(footer:context{
    let p=here().page()
    if not query(<udem-chapter-start>).any(x=>x.location().page()==p){
      align(center,counter(page).display("1"))
    }
  })
  set heading(numbering:if chapter-num{(..ns)=>{let n=ns.pos();if n.len()==1{[Chapitre #n.first() –]}else{numbering("1.1.",..n)}}}else{none})
  show heading:set text(size:18pt,weight:"bold")
  show heading:set par(leading:lead,justify:false,first-line-indent:0pt)
  show heading:set block(above:24pt,below:lead+12pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:16pt)
  show heading.where(level:3):set text(size:14pt)
  show heading.where(level:4):set text(size:12pt,weight:"regular")
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:2):set block(above:12pt,below:lead,sticky:true)
  show heading.where(level:3):set block(above:12pt,below:lead,sticky:true,inset:(left:12.5mm))
  show heading.where(level:4):set block(above:12pt,below:lead,sticky:true,inset:(left:12.5mm))
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:12pt,below:lead,sticky:true,inset:(left:12.5mm))
  show ref:it=>{
    if it.element!=none and it.element.func()==heading and it.element.numbering==none{
      link(it.target,it.element.body)
    }else{it}
  }
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:if numbered-captions{n=>numbering("1.1",counter(heading).get().first(),n)}else{"1"})
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:if numbered-captions{n=>numbering("1.1",counter(heading).get().first(),n)}else{"1"})
  show figure.where(kind:image):set figure.caption(position:if apa-cap{top}else{bottom})
  show figure.where(kind:table):set figure.caption(position:if apa-cap{top}else{bottom})
  set figure.caption(separator:if apa-cap{linebreak()}else{[. – ]})
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show figure.caption:it=>context {
    let label=if it.numbering==none{[]}else{strong([#it.supplement #it.counter.display(it.numbering)])}
    let cap=if apa-cap{[#label#linebreak()#emph(it.body)]}else{[#label. – #it.body]}
    block(width:100%,sticky:true,align(if apa-cap{left}else{center},cap))
  }
  set table(align:left+top,inset:4pt)
  show table:set text(size:11pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:if numbered-captions{n=>[(#counter(heading).get().first().#n)]}else{"(1)"},supplement:[Équation])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt)
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set par(leading:2pt,spacing:3pt)
  let part(t,x,listed:true,chapter:false,owned-heading:false)={
    next()
    if chapter{[#metadata(none)<udem-chapter-start>]}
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
  if "abstract" in slots{part([Résumé],{s("abstract");if meta.keywords.len()>0{parbreak();[#strong[Mots-clés :] #meta.keywords]}})}
  if "abstract-en" in slots{part([Abstract],{
    set text(lang:"en",region:"CA")
    s("abstract-en")
    if g("keywords_en")!=""{parbreak();[#strong[Keywords:] #g("keywords_en")]}
  })}
  if "abstract-other" in slots{part([Résumé dans une autre langue],s("abstract-other"))}
  if doctor and "public-summary" in slots{part([Résumé de vulgarisation],s("public-summary"))}
  context if query(heading.where(outlined:true)).len()>0{part([Table des matières],outline(title:none,depth:5,indent:1em),listed:false)}
  context if query(figure.where(kind:table)).len()>0{part([Liste des tableaux],outline(title:none,target:figure.where(kind:table)))}
  context if query(figure.where(kind:image)).len()>0{part([Liste des figures],outline(title:none,target:figure.where(kind:image)))}
  if "abbreviations" in slots{part([Liste des sigles et abréviations],s("abbreviations"))}
  if named and "dedication" in slots{
    next()
    align(right+top,emph(s("dedication")))
  }
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"))}
  if "foreword" in slots{part([Avant-propos],s("foreword"))}
  next()
  show heading.where(level:1):it=>{
    if it.numbering==none and not chapter-num{
      next()
      [#metadata(none)<udem-chapter-start>]
      it
    }else if it.numbering==none{it}else{
      next()
      [#metadata(none)<udem-chapter-start>]
      if numbered-captions{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      context block(width:100%,above:24pt,below:lead+12pt,sticky:true,align(center,[Chapitre #counter(heading).display("1") – #it.body]))
    }
  }
  if "introduction" in slots{part([Introduction],s("introduction"),chapter:true,owned-heading:true)}
  slots.body
  if "conclusion" in slots{part([Conclusion],s("conclusion"),chapter:true)}
  if "index" in slots{part([Index],s("index"))}
  if slots.bibliography not in (none,[],[ ]){part([Références bibliographiques],render-bib(slots.bibliography,hanging-indent:1em))}
  if "appendix" in slots{part([Annexes],{
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[Annexe #numbering("A",n.first()) –]}else{numbering("A.1.",..n)}})
    counter(heading).update(0)
    show heading.where(level:1):it=>{
      if it.numbering==none{it}else{
        if numbered-captions{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
        }
        context block(width:100%,sticky:true,align(center,[Annexe #counter(heading).display("A") – #it.body]))
      }
    }
    show figure.where(kind:image):set figure(numbering:if numbered-captions{n=>numbering("A.1",counter(heading).get().first(),n)}else{"1"})
    show figure.where(kind:table):set figure(numbering:if numbered-captions{n=>numbering("A.1",counter(heading).get().first(),n)}else{"1"})
    set math.equation(numbering:if numbered-captions{n=>[(#numbering("A.1",counter(heading).get().first(),n))]}else{"(1)"})
    s("appendix")
  })}
  if "special-documents" in slots{part([Documents spéciaux],s("special-documents"))}
}

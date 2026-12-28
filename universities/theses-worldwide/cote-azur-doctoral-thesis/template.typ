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
  let jury=if named{g("jury").split("\n").filter(x=>x!="").map(x=>x.split(" | "))}else{()}
  let surname(a)={
    let words=a.first().split(" ")
    let caps=words.filter(w=>w==upper(w))
    if caps.len()>0{caps.join(" ")}else{words.last()}
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:0mm,bottom:15mm,left:0mm,right:0mm),numbering:none,header:none,footer:none)
  set text(font:latin-sans,lang:"fr",region:"FR",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  block(width:100%,fill:rgb("#007d9c"),inset:18mm,{
    set text(fill:white,weight:"bold")
    [UNIVERSITÉ CÔTE D’AZUR]
    if g("doctoral_school")!=""{linebreak();g("doctoral_school")}
    v(47mm)
    align(center,text(size:28pt,[THÈSE DE DOCTORAT]))
  })
  block(width:100%,inset:(left:13mm,right:13mm),{
    align(center,{
      text(size:26pt,meta.title)
      if g("subtitle")!=""{v(3pt);text(font:latin-serif,size:20pt,g("subtitle"))}
      v(12pt)
      if author!=""{text(size:24pt,weight:"bold",author)}
      if g("laboratory")!=""{parbreak();text(size:14pt,g("laboratory"))}
    })
    v(15pt)
    grid(columns:(1fr,1.2fr),column-gutter:8mm,align:left+top,
      {
        text(weight:"bold",[Présentée en vue de l’obtention du grade de docteur])
        parbreak()
        if g("discipline")!=""{[en #g("discipline")];parbreak()}
        [d’Université Côte d’Azur]
        if g("partner")!=""{parbreak();[en cotutelle avec #g("partner")]}
        if named and g("advisor")!=""{
          parbreak()
          [#strong[Dirigée par :] #g("advisor")#if g("coadvisor")!=""{if g("partner")!=""{" / "}else{[, ]};g("coadvisor")}]
        }
        if named and g("coencadrant")!=""{parbreak();[#strong[Co-encadrée par :] #g("coencadrant")]}
        if g("defense_date")!=""{parbreak();[#strong[Soutenue le :] #g("defense_date")]}
      },{
        if jury.len()>0{
          text(weight:"bold",[Devant le jury, composé de :])
          parbreak()
          set text(size:9pt)
          for a in jury.sorted(key:surname){a.first();linebreak()}
        }
      })
  })
  next()
  set page(margin:(top:25mm,bottom:25mm,left:25mm,right:25mm),numbering:"1",footer:context{
    set text(size:8pt)
    align(right,counter(page).display("1"))
  })
  counter(page).update(1)
  block(width:100%,stroke:.5pt,inset:10mm,{
    align(center,{
      text(size:26pt,meta.title)
      if g("subtitle")!=""{parbreak();text(size:18pt,g("subtitle"))}
      if g("title_en")!=""{v(8pt);text(size:17pt,g("title_en"))}
      if g("subtitle_en")!=""{parbreak();g("subtitle_en")}
    })
    v(16mm)
    if named and jury.len()>0{
      [Jury :]
      let groups=(
        ("Direction de thèse",("direct","supervis")),
        ("Présidence du jury",("présid","presid","chair")),
        ("Rapporteurs",("rapport","reviewer")),
        ("Examinateurs",("examin",)),
        ("Invités",("invit","guest")),
      )
      let role(a)=lower(a.at(2,default:""))
      let belongs(a,t)=t.any(t=>role(a).contains(t))
      for (label,keys) in groups{
        let entries=jury.filter(a=>belongs(a,keys))
        if entries.len()>0{
          v(8pt)
          text(weight:"bold",label)
          parbreak()
          for a in entries{
            [#a.first()#if a.at(1,default:"")!=""{[, #a.at(1)]}]
            parbreak()
          }
        }
      }
      for a in jury.filter(a=>not groups.any(x=>belongs(a,x.at(1)))){
        [#a.first()#if a.at(1,default:"")!=""{[, #a.at(1)]}#if a.at(2,default:"")!=""{[, #a.at(2)]}]
        parbreak()
      }
    }
  })
  next()
  set text(font:latin-serif,size:12pt)
  set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(font:latin-sans,size:24pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(size:14pt,weight:"regular")
  show heading.where(level:2):set block(above:12pt,below:22.5pt,sticky:true)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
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
  let summary(title,subtitle,x,keywords,klabel)={
    set text(size:10pt)
    set par(leading:1.6pt,spacing:1.6pt)
    strong(title)
    if subtitle!=""{linebreak();strong(subtitle)}
    line(length:100%,stroke:.5pt)
    x
    if keywords!=""{parbreak();[#strong(klabel) #keywords]}
    line(length:100%,stroke:.5pt)
  }
  if "abstract" in slots{part([Résumé et mots-clés],summary(meta.title,g("subtitle"),s("abstract"),meta.keywords,[Mots-clés :]))}
  if "abstract-en" in slots{part([Abstract and keywords],{
    set text(lang:"en",region:"GB")
    summary(g("title_en"),g("subtitle_en"),s("abstract-en"),g("keywords_en"),[Keywords:])
  })}
  if named and "dedication" in slots{part([Dédicace],align(right,emph(s("dedication"))),listed:false)}
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"))}
  context if query(figure.where(kind:image)).len()>0{part([Table des figures],outline(title:none,target:figure.where(kind:image)))}
  context if query(figure.where(kind:table)).len()>0{part([Liste des tableaux],outline(title:none,target:figure.where(kind:table)))}
  context if query(heading.where(outlined:true)).len()>0{part([Table des matières],outline(title:none,depth:4,indent:1em),listed:false)}
  next()
  show heading.where(level:1):it=>{
    if it.numbering==none{it}else{
      next()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,above:12pt,below:8.7pt,sticky:true,[Chapitre #counter(heading).display("1") — #it.body])
    }
  }
  if "introduction" in slots{part([Introduction],{set par(spacing:8.7pt+6pt);s("introduction")},owned-heading:true)}
  {set par(spacing:8.7pt+6pt);slots.body}
  if "conclusion" in slots{part([Conclusion],{set par(spacing:8.7pt+6pt);s("conclusion")} )}
  if slots.bibliography not in (none,[],[ ]){part([Références],render-bib(slots.bibliography,hanging-indent:1em))}
  if "appendix" in slots{
    part([Annexes],{
      set heading(numbering:"A.1", supplement: [Annexe])
      counter(heading).update(0)
      show heading.where(level:1):it=>{
        if it.numbering==none{it}else{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          context block(width:100%,above:12pt,below:8.7pt,sticky:true,[Annexe #counter(heading).display("A") — #it.body])
        }
      }
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      set par(spacing:8.7pt+6pt)
      s("appendix")
    })
  }
}

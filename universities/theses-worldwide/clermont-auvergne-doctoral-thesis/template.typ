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
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:38mm,bottom:22mm,left:38mm,right:33mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"fr",region:"FR",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  align(center,{
    strong([UNIVERSITÉ CLERMONT AUVERGNE])
    if g("doctoral_school")!=""{v(4pt);text(size:17.2pt,weight:"bold",upper(g("doctoral_school")))}
    if g("school_full")!=""{parbreak();text(size:10.9pt,upper(g("school_full")))}
    if g("laboratory")!=""{parbreak();text(size:10.9pt,g("laboratory"))}
    if g("partner")!=""{parbreak();[En cotutelle avec #g("partner")]}
    v(22pt)
    text(size:24.8pt,weight:"bold",[T H È S E])
    parbreak()
    [pour obtenir le titre de]
    v(6pt)
    text(size:17.2pt,weight:"bold",[Docteur#if g("discipline")!=""{[ en #g("discipline")]}])
    if author!=""{
      v(3pt)
      [Présentée et soutenue par]
      parbreak()
      text(size:17.2pt,author)
    }
    v(16pt)
    text(size:14.3pt,weight:"bold",meta.title)
    if g("subtitle")!=""{v(5pt);text(size:14.3pt,g("subtitle"))}
    if named and g("advisor")!=""{v(12pt);text(size:14.3pt,[Thèse dirigée par #g("advisor")#if g("coadvisor")!=""{[ et #g("coadvisor")]}])}
    if g("defense_date")!=""{parbreak();[soutenue le #g("defense_date")]}
  })
  if jury.len()>0{
    v(8pt)
    strong[Jury :]
    set text(size:10pt)
    set par(leading:2.5pt,spacing:2.5pt,first-line-indent:0pt)
    let cells=()
    for a in jury{
      cells.push(emph([#a.at(2,default:"") :]))
      cells.push([#strong(a.first())#if a.at(1,default:"")!=""{[, #a.at(1)]}])
    }
    block(inset:(left:7mm),grid(columns:(32mm,1fr),column-gutter:2.5mm,row-gutter:2pt,align:left+top,..cells))
  }
  next()
  let folio(style)=context{
    let start=if style=="1"{query(<uca-body-start>).first(default:none)}else{none}
    let p=if start!=none{here().page()-start.location().page()+1}else{counter(page).get().first()}
    let number=numbering(style,p)
    set text(size:10.9pt,weight:"bold")
    let h=query(heading.where(level:1)).filter(x=>x.location().page() <= here().page() and (start==none or x.location().page()>=start.location().page()))
    let label=if h.len()>0 and h.last().location().page() < here().page(){
      let v=h.last()
      if v.numbering!=none and style=="1"{[Chapitre #(counter(heading).at(v.location()).first()). #v.body]}else{v.body}
    }else{[]}
    grid(columns:(1fr,1fr),align:(left,right),if calc.odd(p){label}else{number},if calc.odd(p){number}else{label})
    line(length:100%,stroke:.5pt)
  }
  set page(margin:(top:38mm,bottom:36mm,inside:38mm,outside:33mm),numbering:none,header:folio("i"),header-ascent:8mm)
  counter(page).update(1)
  set text(size:10.9pt,weight:"regular")
  set par(leading:3.3pt,spacing:3.3pt,first-line-indent:6mm,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:24.8pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:3.3pt,sticky:true)
  show heading.where(level:2):set text(size:14.3pt)
  show heading.where(level:2):set block(above:12pt,below:14.1pt,sticky:true)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:3):set block(above:8pt,below:10.4pt,sticky:true)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.9pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:8pt,below:12.4pt,sticky:true)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  set figure.caption(position:bottom,separator:[ – ])
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.caption:set text(size:10.9pt)
  show figure.caption:set par(leading:3.3pt,spacing:3.3pt,first-line-indent:0pt)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,it))
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table:set text(size:10pt)
  show table:set par(leading:2.5pt,spacing:2.5pt,first-line-indent:0pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Équation])
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  let front(t,x,listed:false)={
    next()
    show heading:set text(size:14.3pt)
    heading(numbering:none,outlined:listed,t)
    x
  }
  let part(t,x,listed:true,owned-heading:false)={
    let slot-nodes=if owned-heading{if x.has("children"){x.children}else{(x,)}}else{()}
    let owned-root=if owned-heading{slot-nodes.position(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))}
    let remaining-slot=if owned-root==none{x}else{(slot-nodes.slice(0,owned-root)+slot-nodes.slice(owned-root+1)).join()}

    next()
    show heading:set align(right)
    if owned-root==none{heading(numbering:none,outlined:listed,t)}else{{set heading(numbering:none,outlined:listed);slot-nodes.at(owned-root)}}
    v(24pt)
    remaining-slot
  }
  if "abstract" in slots{front([Résumé],{s("abstract");if meta.keywords.len()>0{parbreak();[#strong[Mots clés :] #meta.keywords]}})}
  if "abstract-en" in slots{front([Abstract],{
    set text(lang:"en",region:"GB")
    if g("title_en")!=""{strong(g("title_en"));parbreak()}
    s("abstract-en")
    if g("keywords_en")!=""{parbreak();[#strong[Keywords:] #g("keywords_en")]}
  })}
  if named and "dedication" in slots{front([Dédicace],align(right,emph(s("dedication"))))}
  if named and "acknowledgements" in slots{front([Remerciements],s("acknowledgements"))}
  if named and "publications" in slots{front([Valorisations scientifiques],s("publications"))}
  if "resume-extended" in slots{front([Résumé substantiel],s("resume-extended"))}
  context if query(heading.where(outlined:true)).len()>0{part([Table des matières],outline(title:none,depth:4,indent:1em),listed:false)}
  if "abbreviations" in slots{part([Liste d’abréviations],s("abbreviations"))}
  context if query(figure.where(kind:image)).len()>0{part([Table des figures],outline(title:none,target:figure.where(kind:image)),listed:false)}
  context if query(figure.where(kind:table)).len()>0{part([Liste des tableaux],outline(title:none,target:figure.where(kind:table)),listed:false)}
  next()
  set page(header:folio("1"))
  counter(page).update(1)
  show heading.where(level:1):it=>{
    if it.numbering==none{it}else{
      next()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,above:12pt,below:34pt,sticky:true,{
        align(right,{
          text(size:14.3pt,[Chapitre #counter(heading).display("1")])
          v(6pt)
          it.body
        })
        v(20pt)
        line(length:100%,stroke:.5pt)
      })
    }
  }
  [#metadata(none)<uca-body-start>]
  if "introduction" in slots{part([Introduction],s("introduction"),owned-heading:true)}
  slots.body
  if "conclusion" in slots{part([Conclusion],s("conclusion"))}
  if "appendix" in slots{
    part([Annexes],{
      set heading(numbering:"A.1", supplement: [Annexe])
      counter(heading).update(0)
      show heading.where(level:1):it=>{
        if it.numbering==none{it}else{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          context block(width:100%,above:12pt,below:12pt,sticky:true,[Annexe #counter(heading).display("A") — #it.body])
        }
      }
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      s("appendix")
    })
  }
  if slots.bibliography not in (none,[],[ ]){part([Bibliographie],render-bib(slots.bibliography,hanging-indent:1em))}
}

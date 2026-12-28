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
  let navy=rgb("#222942")
  let orange=rgb("#e76f36")
  let stripe()={
    place(top+left,dx:14mm,dy:12mm,rect(width:32mm,height:273mm,fill:navy,stroke:none))
    place(bottom+left,dx:14mm,dy:-12mm,polygon((0mm,44mm),(32mm,0mm),(32mm,74mm),(0mm,74mm),fill:orange,stroke:none))
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:15mm,bottom:15mm,left:48mm,right:17mm),numbering:none,header:none,footer:none,background:stripe())
  set text(font:latin-sans,lang:"fr",region:"FR",size:11pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:false)
  align(right,text(size:13pt,weight:"bold",[Université Grenoble Alpes]))
  text(size:13pt,[THÈSE])
  linebreak()
  [Pour obtenir le grade de]
  v(3pt)
  align(center,text(size:13pt,weight:"bold",[DOCTEUR DE L’UNIVERSITÉ GRENOBLE ALPES]))
  if g("partner")!=""{align(center,strong([en cotutelle avec #g("partner")]))}
  if g("doctoral_school")!=""{par([École doctorale : #g("doctoral_school")])}
  if g("discipline")!=""{par([Spécialité : #g("discipline")])}
  if g("laboratory")!=""{par([Unité de recherche : #g("laboratory")])}
  v(4pt)
  text(size:15pt,weight:"bold",meta.title)
  if g("title_en")!=""{v(3pt);text(size:15pt,weight:"bold",g("title_en"))}
  if author!=""{
    v(4pt)
    [Présentée par :]
    linebreak()
    text(size:14pt,weight:"bold",author)
  }
  if named{
    set text(size:10.5pt)
    set par(leading:1.5pt,spacing:2pt,first-line-indent:0pt,justify:false)
    let group(t,k)=if g(k)!=""{
      v(3pt)
      text(size:11pt,fill:orange,t)
      linebreak()
      block(width:100%,inset:(left:3mm),stroke:(left:.6pt+orange),{
        for member in g(k).split("\n").filter(x=>x!=""){
          let a=member.split(" | ")
          grid(columns:(.69fr,.31fr),gutter:2mm,align:left+top,
            if a.len()>=2{[#strong(a.first())#linebreak()#a.at(1)]}else{strong(a.first())},
            a.at(2,default:""))
        }
      })
    }
    group([Direction de thèse :],"supervisors")
    group([Rapporteurs :],"rapporteurs")
    if g("defense_date")!=""{
      group([Thèse soutenue publiquement le #strong(g("defense_date")), devant le jury composé de :],"jury")
    }else{group([Jury :],"jury")}
    group([Invités :],"invited")
  }else if g("defense_date")!=""{parbreak();v(3pt);text(fill:orange,[Thèse soutenue publiquement le #g("defense_date")])}
  next()
  set page(margin:(top:20mm,bottom:20mm,left:30mm,right:20mm),background:none,
    numbering:"1",
    header:context {
      let p=here().page()
      let h=query(heading.where(level:1)).filter(x=>x.location().page()<=p)
      set text(font:latin-sans,size:11pt)
      set par(first-line-indent:0pt,justify:false)
      if h.len()>0{h.last().body}else{meta.title}
      line(length:100%,stroke:.5pt)
    },
    footer:context {
      line(length:100%,stroke:.5pt)
      set text(font:latin-sans,size:12pt)
      align(right,[#counter(page).get().first()/#counter(page).final().first()])
    },
    header-ascent:5mm,footer-descent:8mm)
  counter(page).update(1)
  set text(font:latin-sans,size:12pt)
  set par(leading:4pt,spacing:12pt,first-line-indent:0pt,justify:true)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()<=4{numbering("1.1",..n)}else{numbering("A.1",..n.slice(4))}
  })
  show heading:set text(font:latin-serif,size:24pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:16pt,below:16pt,sticky:true)
  show heading.where(level:2):set text(size:20pt)
  show heading.where(level:3):set text(size:16pt)
  show heading.where(level:4):set text(size:14pt)
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:13pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure(supplement:[Tableau],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show figure.where(kind:table):set table(stroke:.5pt)
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Équation])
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
  if "abstract" in slots{part([Résumé],{s("abstract");if meta.keywords.len()>0{parbreak();[Mots clés : #meta.keywords]}},listed:false)}
  if "abstract-en" in slots{part([Abstract],{set text(lang:"en",region:"GB");s("abstract-en");if g("keywords_en")!=""{parbreak();[Keywords: #g("keywords_en")]}},listed:false)}
  if named and "dedication" in slots{part([Partie liminaire],align(right,emph(s("dedication"))),listed:false)}
  if named and "acknowledgements" in slots{part([Remerciements],s("acknowledgements"),listed:false)}
  context if query(heading.where(outlined:true)).len()>0{
    part([Sommaire],outline(title:none,depth:3,indent:1em),listed:false)
  }
  if "introduction" in slots{part([Introduction],s("introduction"),owned-heading:true)}
  next()
  {
    show heading.where(level:1):it=>{
      if it.numbering!=none{next()}
      it
    }
    slots.body
  }
  if "conclusion" in slots{part([Conclusion],s("conclusion"),owned-heading:true)}
  if "appendix" in slots{
    part([Annexes],{
      set heading(numbering:(..ns)=>[Annexe #numbering("1.1",..ns.pos()) –])
      counter(heading).update(0)
      s("appendix")
    })
  }
  context if query(figure).len()>0{
    part([Tables],{
      if query(figure.where(kind:image)).len()>0{
        heading(level:2,numbering:none,[Table des figures])
        outline(title:none,target:figure.where(kind:image))
      }
      if query(figure.where(kind:table)).len()>0{
        heading(level:2,numbering:none,[Index des tableaux])
        outline(title:none,target:figure.where(kind:table))
      }
    })
  }
  if slots.bibliography not in (none,[],[ ]){part([Bibliographie],render-bib(slots.bibliography,hanging-indent:1em))}
  context if query(heading.where(outlined:true)).len()>0{
    part([Table des matières],outline(title:none,indent:1em),listed:false)
  }
}

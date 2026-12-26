#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let priv(k)=if named{get(k)}else{""}
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let fs=14pt
  let lead=10.15pt
  let pitch=24.15pt
  let single=2.1pt
  let val(x)=if has(x){x}else{box(width:52pt,repeat[.])}
  let next()=pagebreak(weak:true)
  let split(x)=if has(x){x.split(";")}else{()}
  let cont=block({[(suite)];v(4pt)})
  show: oni-academic-defaults.with(continued:(none,cont,cont),repeat-caption:true,mark-first:false)
  set document(title:meta.title,author:if has(candidate){(candidate,)}else{()})
  set text(font:latin-serif,size:fs,top-edge:fs,bottom-edge:0pt,lang:"fr",region:"TN",fill:black)
  set page(paper:"a4",margin:(left:3cm,right:2cm,y:2cm),numbering:none,header:none,footer:none)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
  let school()={
    set text(size:16pt,top-edge:16pt,weight:"bold")
    set par(leading:2.4pt,spacing:2.4pt,justify:false)
    align(center,[UNIVERSITE DE MONASTIR\ FACULTE DE PHARMACIE DE MONASTIR])
  }
  // The official cover is white, with the thesis title in a bordered panel.
  {
    set text(size:16pt,top-edge:16pt,bottom-edge:0pt,weight:"bold")
    set par(leading:2.4pt,spacing:2.4pt,justify:false)
    v(9pt)
    school()
    v(15pt)
    align(center,[Année universitaire #val(get("study_year"))\ N° d’ordre #val(priv("order"))])
    v(28pt)
    align(center,[THESE])
    v(14pt)
    align(center,[En vue de l’obtention du diplôme national de\ DOCTEUR EN PHARMACIE])
    v(46pt)
    block(width:100%,stroke:1.5pt,inset:15pt,{
      set text(size:20pt,top-edge:20pt,bottom-edge:0pt)
      set par(leading:4pt,spacing:4pt)
      align(center,block(width:100%,inset:(y:30pt),meta.title))
    })
    v(28pt)
    [Présentée et soutenue publiquement le : #val(priv("defense_date"))]
    linebreak()
    [Par : #val(candidate)]
    v(36pt)
    grid(columns:(1.4fr,1fr),column-gutter:10pt,align:(left+top,left+top),
      block(width:100%,stroke:(right:1pt),inset:(right:8pt),{
        [Jury :]
        linebreak()
        [Président : #val(priv("president"))]
        linebreak()
        [Membres :]
        for n in split(priv("members")){block(width:100%,inset:(left:10mm),n)}
      }),
      block(width:100%,{
        [Directeur(s) :]
        for n in split(priv("advisor")){block(width:100%,n)}
        if not has(priv("advisor")){linebreak();val("")}
      }))
  }
  next()
  set heading(numbering:"1.1.1.1",supplement:[Chapitre])
  show heading:set text(size:fs,weight:"bold",top-edge:fs,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(sticky:true,above:pitch,below:pitch,width:100%)
  show heading.where(level:1):h=>block(width:100%,sticky:true,above:0pt,below:pitch,{
    set text(size:16pt,top-edge:16pt,bottom-edge:0pt,weight:"bold")
    [#if h.numbering!=none{context counter(heading).display(h.numbering);[ ]}#upper(h.body)]
  })
  let front(title,body,listed:false,owned-heading:false)={
    let slot-nodes=if owned-heading{if body.has("children"){body.children}else{(body,)}}else{()}
    let owned-root=if owned-heading{slot-nodes.position(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))}
    let remaining-slot=if owned-root==none{body}else{(slot-nodes.slice(0,owned-root)+slot-nodes.slice(owned-root+1)).join()}

    next()
    if owned-root==none{heading(level:1,numbering:none,outlined:listed,title)}else{{set heading(numbering:none,outlined:listed);slot-nodes.at(owned-root)}}
    remaining-slot
  }
  if has(s("faculty-list")){front([LISTE DES ENSEIGNANTS],s("faculty-list"))}
  if has(s("oath")){front([SERMENT DE GALIEN],s("oath"))}
  if has(s("dedication")) and named{front([DEDICACES],s("dedication"))}
  if has(s("acknowledgements")) and named{front([REMERCIEMENTS],s("acknowledgements"))}
  next()
  heading(level:1,numbering:none,outlined:false,[SOMMAIRE])
  let body-marker=<monastir-numbered-body>
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:lead,inset:(left:(e.level - 1)*6mm),{
      grid(columns:(1fr,auto),align:(left+top,right+top),column-gutter:2pt,[#e.prefix() #if e.level==1{upper(e.body())}else{e.body()} #box(width:1fr,repeat[.])],e.page())
    }))
    outline(title:none,target:selector(heading.where(outlined:true)).after(body-marker),depth:4)
  }
  if has(s("abbreviations")){front([LISTE DES ABREVIATIONS],s("abbreviations"))}
  let list-fig(title,target)=context if query(target).len()>=3{
    next()
    heading(level:1,numbering:none,outlined:false,title)
    {
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:lead,{
        grid(columns:(1fr,auto),align:(left+top,right+top),column-gutter:3pt,[#e.prefix() #e.body() #box(width:1fr,repeat[.])],e.page())
      }))
      outline(title:none,target:target)
    }
  }
  list-fig([LISTE DES TABLEAUX],selector(figure.where(kind:table,outlined:true)).before(<monastir-end-body>))
  list-fig([LISTE DES FIGURES],selector(figure.where(kind:image,outlined:true)).before(<monastir-end-body>))
  if has(s("anti-plagiarism")) and named{front([CHARTE ANTI-PLAGIAT],s("anti-plagiarism"))}
  if has(s("validation")) and named{front([VALIDATION FINALE],s("validation"))}
  next()
  counter(page).update(1)
  counter(heading).update(0)
  set page(numbering:"1",footer:context align(right,counter(page).display("1")))
  [#metadata(none)#body-marker]
  let hnum(..ns)={
    let n=ns.pos()
    if n.len()>=5{[•]}else{numbering("1.1.1.1",..n)}
  }
  set heading(numbering:hnum)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:table):set figure(numbering:"I",supplement:[Tableau])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(center,[#if c.numbering!=none{strong([#c.supplement #c.counter.display(c.numbering) : ])}#c.body])
    if c.position==top{v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show ref:r=>if r.element!=none and r.element.func()==figure{strong(r)}else{r}
  // The CSL citation links remain live; only the bibliography-number destinations are styled.
  show link:l=>if repr(l.dest).starts-with("<oni-ref-"){strong(l)}else{l}
  set math.equation(numbering:"(1)",supplement:[Équation])
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let plain(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join()}else{""}
  let groups(body)={
    let out=()
    let h=none
    let pre=()
    let tail=()
    let empty(x)=x in ([],[ ]) or x.func()==parbreak
    for x in body.at("children",default:(body,)){
      if x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1{
        let k=tail.enumerate().filter(p=>not empty(p.last())).last(default:none)
        let m=if k!=none and k.last().func()==(context []).func(){tail.slice(k.first())}else{()}
        if m.len()>0{tail=tail.slice(0,k.first())}
        if h!=none or tail.any(x=>not empty(x)){out.push((h,pre,tail))}
        h=x
        pre=m
        tail=()
      }else{tail.push(x)}
    }
    if h!=none or tail.len()>0{out.push((h,pre,tail))}
    out
  }
  set par(first-line-indent:(amount:14pt,all:true))
  if has(s("introduction")){front([INTRODUCTION],s("introduction"),listed:true,owned-heading:true)}
  if has(s("body")){
    for (h,pre,b) in groups(s("body")){
      if h!=none{
        next()
        if lower(plain(h.body)) in ("introduction","conclusion","conclusions"){
          set heading(numbering:none)
          pre.join()
          h
          b.join()
        }else{pre.join();h;b.join()}
      }else{b.join()}
    }
  }
  if has(s("conclusion")){front([CONCLUSION],s("conclusion"),listed:true,owned-heading:true)}
  [#metadata(none)<monastir-end-body>]
  next()
  set page(numbering:none,footer:none)
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,outlined:false,numbering:none,[REFERENCES])
    set par(first-line-indent:0pt)
    render-bib(s("bibliography"),size:14pt,leading:lead,entry-spacing:lead,hanging-indent:1.25cm)
  }
  if has(s("appendix")){
    next()
    heading(level:1,outlined:false,numbering:none,[ANNEXES])
    counter(heading).update(0)
    set heading(numbering:"1",outlined:false,supplement:[Annexe])
    show heading.where(level:1):h=>block(width:100%,above:0pt,below:pitch,sticky:true,[ANNEXE #context counter(heading).display(h.numbering) — #h.body])
    for (i,(h,pre,b)) in groups(s("appendix")).enumerate(){
      if h!=none{if i>0{next()};pre.join();h}
      b.join()
    }
  }
  if get("spine",d:"no")=="yes"{
    next()
    set par(leading:2pt,spacing:2pt,justify:false)
    align(center+horizon,rotate(-90deg,reflow:true,block(width:23cm,stroke:.6pt,{
      grid(columns:(auto,4fr,2fr,3fr,auto),align:center+horizon,stroke:.5pt,inset:6pt,
        strong[THESE],meta.title,candidate,[Faculté de pharmacie de Monastir],[#get("study_year")\ N° #priv("order")])
    })))
  }
  // Annex 3: the back cover is independently re-created in text and has two abstracts in 10 pt.
  next()
  {
    school()
    v(12pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    align(center,strong[Thèse en vue de l’obtention du diplôme national de\ DOCTEUR EN PHARMACIE])
    v(14pt)
    let abs-fr=if has(s("abstract")){s("abstract")}else{[]}
    let abs-en=if has(s("abstract-en")){s("abstract-en")}else{[]}
    block(width:100%,stroke:.6pt,{
      block(width:100%,inset:5pt,[#strong[Nom et prénom du candidat :] #candidate\ #strong[Titre :] #meta.title])
      line(length:100%,stroke:.6pt)
      block(width:100%,inset:5pt,{
        align(center,text(size:16pt,top-edge:16pt,weight:"bold")[Résumé])
        v(4pt)
        set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
        set par(leading:1.5pt,spacing:1.5pt,justify:true)
        block(width:100%,height:auto,abs-fr)
      })
      line(length:100%,stroke:.6pt)
      block(width:100%,inset:5pt,{
        set text(lang:"en")
        align(center,text(size:16pt,top-edge:16pt,weight:"bold")[Abstract])
        v(4pt)
        set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
        set par(leading:1.5pt,spacing:1.5pt,justify:true)
        abs-en
      })
      v(2pt)
      line(length:100%,stroke:.6pt)
      block(width:100%,inset:5pt,[#strong[Mots clés (français) :] #meta.keywords_list.join("; ")])
      line(length:100%,stroke:.6pt)
      block(width:100%,inset:5pt,[#strong[Key words (anglais) :] #meta.keywords_en_list.join("; ")])
    })
  }
}

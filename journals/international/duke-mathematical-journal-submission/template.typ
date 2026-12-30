#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show:oni-academic-defaults
  let mode=meta.at("document_part",default:"main")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let lang=meta.lang_code
  let tr(en,fr,de)=if lang=="fr"{fr}else if lang=="de"{de}else{en}
  let short=if has(g("running_title")){g("running_title")}else if has(meta.title) and meta.title.len()<=50{meta.title}else{""}
  let shortnames=if named{if has(g("running_authors")){g("running_authors")}else{let t=people.map(a=>a.name).join(" and ");if has(t) and t.len()<=60{t}else{""}}}else{""}
  let size=11pt
  let baseline=13.6pt
  let small=10pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:1.75in,y:1.5in),header-ascent:35%,header:context{
    let p=here().page()
    if p>1{
      set text(size:9pt)
      let odd=calc.odd(p)
      grid(columns:(1fr,4fr,1fr),align:(left,center,right),if odd{[] }else{str(p)},smallcaps(if odd{short}else{shortnames}),if odd{str(p)}else{[]})
    }
  })
  set text(font:("Latin Modern Roman","New Computer Modern")+latin-serif,size:size,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:15pt,leading:baseline - size,spacing:baseline - size,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:size,weight:"bold")
  show heading:set block(above:17pt,below:7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"normal")
  set enum(numbering:"(i)")
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  set table(inset:3pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show:oni-figures
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has)
  let details()=if named{
    for a in people{
      block(width:100%,above:5pt,below:5pt,{
        set text(size:small)
        set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
        smallcaps(a.name);parbreak()
        if units(a).len()>0{units(a).join("; ");parbreak()}
        for k in ("address","present_address","email","orcid","note"){if has(a.at(k,default:"")){if k=="present_address"{[Present address: ]};a.at(k);parbreak()}}
      })
    }
    if has(s("author-details")){s("author-details")}
  }
  let title()={
    set par(justify:false,first-line-indent:0pt)
    if has(meta.title){block(width:100%,below:18pt,sticky:true,align(center,text(size:12pt,weight:"bold",upper(meta.title))))}
    if named and people.len()>0{
      block(width:100%,below:12pt,align(center,text(size:10pt,smallcaps(people.map(a=>a.name).join(", ",last:" and ")))))
    }
  }
  let abstract()={
    let native=s("abstract")
    let fr=s("abstract-fr")
    let en=s("abstract-en")
    if lang=="fr"{
      if has(native) or has(fr){block(width:100%,inset:(x:20pt),above:8pt,below:10pt,text(size:small,[#strong[Résumé.] #if has(native){native}#if has(fr){parbreak();fr}]))}
      if has(en){block(width:100%,inset:(x:20pt),above:8pt,below:10pt,text(size:small,[#strong[Abstract.] #en]))}
    }else{
      if has(native) or has(en){block(width:100%,inset:(x:20pt),above:8pt,below:10pt,text(size:small,[#strong[Abstract.] #if has(native){native}#if has(en){parbreak();en}]))}
      if has(fr){block(width:100%,inset:(x:20pt),above:8pt,below:10pt,text(size:small,[#strong[Résumé.] #fr]))}
    }
    if has(g("msc_primary")) or has(g("msc_secondary")) or meta.keywords_list.len()>0{
      block(width:100%,above:4pt,below:7pt,text(size:9pt,[
        #if has(g("msc_primary")) or has(g("msc_secondary")){[*2020 Mathematics Subject Classification.* #if has(g("msc_primary")){[Primary #g("msc_primary").]} #if has(g("msc_secondary")){[Secondary #g("msc_secondary").]}];parbreak()}
        #if meta.keywords_list.len()>0{[*Key words and phrases.* #meta.keywords_list.join(", ")]}
      ]))
    }
  }
  let plain(c)={
    if c==none{return ""}
    if c.func()==text{c.text}
    else if c.has("children"){c.children.map(plain).join()}
    else if c.has("body"){plain(c.body)}
    else{""}
  }
  let caption-parts(c)={
    if c==none{return ()}
    if c.func()==text{(c.text,)}
    else if c.has("children"){c.children.map(caption-parts).flatten()}
    else if c.has("body"){caption-parts(c.body)}
    else{()}
  }
  show image: it=>context{[#metadata(it.at("alt",default:none))<dmj-image-alt>#it]}
  let alt-inventory()=context{
    let entries=query(selector(<dmj-image-alt>).before(here()))
    let captions=query(selector(figure.where(kind:image)).before(here())).map(f=>((if f.caption!=none{plain(f.caption.body)}else{""},)+caption-parts(f.body))).flatten()
    if entries.len()>0{
      pagebreak(weak:true)
      heading(numbering:none,outlined:false,tr("Image alternative text inventory","Inventaire des textes alternatifs","Image alternative text inventory"))
      for (j,e) in entries.enumerate(){
        let a=e.value
        block(width:100%,above:8pt,[
          *#tr("Image","Image","Image") #(j+1), #tr("page","page","page") #counter(page).at(e.location()).first():*
          #if has(a) and a not in captions{a}else{tr("Alternative text not supplied.","Texte alternatif non fourni.","Alternative text not supplied.")}
        ])
      }
    }
  }
  let section(label,v)=if has(v){block(width:100%,above:baseline,below:baseline/2,[#strong(label) #v]);parbreak()}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,tr("References","Références","Literatur"))
    if has(s("bibliography")){render-bib(s("bibliography"),size:small,leading:3.9pt,entry-spacing:1pt,hanging-indent:29pt)}else{s("bib_manual")}
  }
  let elems(x)=x.fields().at("children",default:(x,))
  let section-content(run,ch,appendix)={
    let num(n)=if ch==0{str(n)}else{numbering(if appendix{"A.1"}else{"1.1"},ch,n)}
    set math.equation(numbering:n=>[(#num(n))])
    show figure.where(kind:"theorem"):set figure(numbering:num)
    show figure.where(kind:"lemma"):set figure(numbering:num)
    show figure.where(kind:"proposition"):set figure(numbering:num)
    show figure.where(kind:"corollary"):set figure(numbering:num)
    show figure.where(kind:"definition"):set figure(numbering:num)
    show figure.where(kind:"algorithm"):set figure(numbering:num)
    set figure(numbering:num) if appendix
    oni-run-in-headings(run.join(),levels:range(3,11))
  }
  let body(content,appendix:false)=context{
    let ch=counter(heading).get().first()
    let run=()
    for item in elems(content){
      if item.func()==heading and item.at("depth",default:1)==1{
        if run.len()>0{section-content(run,ch,appendix)}
        run=()
        ch+=1
        counter(math.equation).update(0)
        for kind in ("theorem","lemma","proposition","corollary","definition","algorithm"){counter(figure.where(kind:kind)).update(0)}
        if appendix{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)}
      }
      run.push(item)
    }
    if run.len()>0{section-content(run,ch,appendix)}
  }
  let supplement()={
    heading(numbering:none,tr("Supplementary material","Matériel supplémentaire","Zusatzmaterial"))
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary")
  }
  title()
  if mode=="supplement"{supplement();bib()}
  else{abstract();section(tr([AI disclosure.],[Déclaration sur l’IA.],[AI disclosure.]),s(if named{"ai-declaration"}else{"ai-declaration-blind"}));section(tr([Funding.],[Financement.],[Funding.]),s(if named{"funding"}else{"funding-blind"}))}
  if mode in ("main","complete"){
    if g("contents",d:false){
      block(width:100%,above:12pt,below:12pt,text(size:9pt,outline(title:tr("Contents","Sommaire","Inhalt"),depth:1)))
    }
    if has(s("body")){body(s("body"))}
    s("figures")
    s("tables")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{block(width:100%,above:baseline,below:baseline/2,sticky:true,align(center,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])))}
      let ap=s("appendix")
      body(if elems(ap).any(x=>x.func()==heading and x.at("depth",default:1)==1){ap}else{heading(depth:1)[Appendix]+ap},appendix:true)
    }
    if named{section([Acknowledgements.],s("acknowledgements"))}
    bib()
    details()
    if has(s("supplementary")){pagebreak(weak:true);supplement()}
    if mode=="complete"{alt-inventory()}
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let end-art=true
  let leading=8.7pt
  let notes-at-end=false
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:g("title"),author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:0pt,all:false),leading:leading,spacing:8.7pt,justify:false)
  show strong:it=>it.body
  show table.header:set text(weight:"regular")
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"regular")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt,leading:leading,spacing:8.7pt)
  show heading.where(level:2):set text(size:14pt,weight:"regular")
  show heading.where(level:3):set text(size:14pt,weight:"regular")
  show heading.where(level:1):set align(left)
  show heading.where(level:1):set text(size:14pt,weight:"regular")
  show heading.where(level:4):set text(size:14pt,weight:"regular")
  show heading.where(level:5):set text(size:14pt,weight:"regular")
  set figure(gap:8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tableau])
  set figure.caption(separator:[: ])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:leading,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:0pt)
  show raw.where(block:true):oni-raw-block
  let sect(label,key)=if available(key){heading(numbering:none,label);s(key);parbreak()}
  let title-block(t:g("title"))=if has(t){block(width:100%,below:12pt,sticky:true,align(left,text(size:14pt,weight:"regular",t)))}
  let identity(bio:true)={
    if not named{return}
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let all=authors.map(units).flatten().dedup()
    if authors.len()>0{
      block(width:100%,align(center,authors.map(a=>[#text(size:12pt,a.name)#if units(a).len()>0{super(units(a).map(u=>str(all.position(v=>v==u)+1)).join(","))}]).join(linebreak())))
      for (i,u) in all.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      if selected.len()==0 and fallback!=none{selected=(fallback,)}
      for a in selected{if has(a.at("email",default:"")){block(width:100%,align(center,[Correspondance : #a.name; #a.email]))}}
      for a in authors{if has(a.at("orcid",default:"")){block(width:100%,align(center,[ORCID: #a.name — #a.orcid]))};if has(a.at("address",default:"")){block(width:100%,align(center,[#a.name: #a.address]))};if has(a.at("phone",default:"")){block(width:100%,align(center,[#a.name — Téléphone : #a.phone]))}}
    }
    if bio{sect("Author note","author-note");sect("Social media","social-media");sect("Present address","present-address")}
  }
  let contributors()=if named and available("author-bios"){heading(numbering:none)[Biographical notes];s("author-bios");parbreak()}
  let word-count()=if has(g("word_count")){block([Word count: #g("word_count")])}
  let front()={
    if has(g("title")){block(width:100%,below:12pt,sticky:true,align(left,text(size:14pt,weight:"regular",g("title"))))};identity();word-count()
  }
  let declarations()={
    let k(base)=if named{base}else{base+"-blind"}
    sect("CRediT roles",k("author-contributions"))
    sect("Disclosure statement",k("conflicts"))
    
    sect("Data availability statement",k("data-availability"))
    sect("Ethics",k("ethics"))

    sect("Preregistration",k("preregistration"))
  }
  let body-with-ai()={
    let b=s("body")
    let key=if named{"ai-methods"}else{"ai-methods-blind"}
    if not available(key){return b}
    let raw=b
    let bits=if has(raw){raw.at("children",default:(raw,))}else{()}
    let method=bits.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods],[Methodology]))
    let stop=if method==none{none}else{range(method+1,bits.len()).find(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)}
    if stop==none{bits.join();heading(level:if method==none{1}else{2},numbering:none)[Use of generative AI];s(key);parbreak()}
    else{bits.slice(0,stop).join();heading(level:2,numbering:none)[Use of generative AI];s(key);parbreak();bits.slice(stop).join()}
  }
  let refs()=none
  let appendix() = {
    let material=s("appendix")
    if not has(material) {return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let count=calc.max(1,cuts.len())
    for i in range(count) {
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        set heading(supplement:[Annexe],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h=>block(width:100%,above:12pt,below:6pt,sticky:true,[Annexe #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}])
        if cuts.len()==0 {heading(level:1,[Annexe])}
        pieces.slice(start,end).join()
      }
    }
  }
  let nc=counter("cccs-endnote")
  set footnote.entry(separator:if notes-at-end{none}else{line(length:30%)},clearance:if notes-at-end{0pt}else{8pt},gap:0pt,indent:0pt)
  show footnote.entry:e=>if notes-at-end{[]}else{e}
  show footnote:f=>context{
    if not notes-at-end{return f}
    nc.step()
    context{
      let n=nc.get().first()
      [#metadata((n:n,body:f.body))<cccs-endnote>#link(label("cccs-endnote-"+str(n)),super(str(n)))]
    }
  }
  let endnotes(manual:true)=context{
    let entries=query(<cccs-endnote>).map(m=>m.value)
    if entries.len()>0 or (manual and (available("endnotes") or available("notes") or available("bib_manual"))){
      heading(numbering:none)[Notes]
      for e in entries{block(width:100%,[#metadata(none)#label("cccs-endnote-"+str(e.n))#e.n. #e.body])}
      if manual{s("endnotes");s("notes");s("bib_manual")}
    }
  }
  let table-body(body)=context{
    let owner=here()
    let c=counter("cccs-table-note")
    c.update(0)
    {
      show footnote:f=>context{c.step();context{let mark=numbering("a",c.get().first());[#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<cccs-note>#super(mark)]}}
      body
    }
    context for e in query(<cccs-note>).map(m=>m.value).filter(e=>e.owner==owner){block(width:100%,above:4pt,[#super(e.mark) #e.body])}
  }
  show footnote.entry:e=>context{if not query(<cccs-note>).any(m=>m.value.loc==e.note.location()) and not query(<cccs-hidden-body-note>).any(m=>m.value==e.note.location()){e}}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:());if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or (f.kind==table and (source-only or mode=="tables")){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let alts=graphic-alt(original).filter(v=>has(v) and v!=number-text(title))
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:alts.join("; ")))<cccs-art>])
        if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Fig. #n]))}
      }else if not source-only{f}
    }
    show table:t=>{if source-only or mode=="tables"{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Tableau],alt:""))<cccs-art>])}else{t}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>{pdf.artifact([#metadata(f.location())<cccs-hidden-body-note>]);[]}
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let display-content()={s("body");s("tables");s("figures")}
  let deferred(kind,captions:false,artwork:false)=context{
    let entries=query(<cccs-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions and entries.len()>0{if mode!="captions"{pagebreak(weak:true)};heading(numbering:none)[Liste des illustrations]}
    for (i,r) in entries.enumerate(){
      if not captions and ((i==0 and mode not in ("figures","tables","captions")) or i>0){pagebreak(weak:true)}
      let cap=if r.n!=none{block(width:100%,sticky:true,[#r.supplement #r.n. #if r.title!=none{r.title}])}
      if kind==table{table-body(cap);table-body(r.body)}
      else if captions{cap;if has(r.alt){block([Description textuelle : #r.alt])}}
      else if artwork{oni-figure(r.body,kind:image,caption:none);if mode!="complete"{cap}}
      if kind==table or captions or (artwork and mode!="complete"){
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        r.footnotes
      }
    }
    
  }
  let source()={display-content();appendix()}
  let count-chars()=if has(g("character_count")){block([Nombre de signes : #g("character_count")])}
  let utility()={
    title-block()
    if has(g("title_en")){block([Titre anglais : #g("title_en")])}
    if named{identity(bio:false);sect("Notice biobibliographique","author-bios");sect("Note de l’auteur","author-note")}
    sect("Résumé","abstract");sect("Abstract","abstract-en")
    if meta.keywords_list.len()>0{block([Mots-clés : #meta.keywords_list.join(", ")])}
    if has(g("keywords_en")){block([Keywords: #g("keywords_en")])}
    count-chars()
    sect("Déclaration d’utilisation de l’IA",if named{"ai-declaration"}else{"ai-declaration-blind"})
    if named{sect("Remerciements","acknowledgements");sect("Financement","funding")}
    sect("Conflits d’intérêts",if named{"conflicts"}else{"conflicts-blind"})
    sect("Éthique",if named{"ethics"}else{"ethics-blind"})
    sect("Disponibilité des données",if named{"data-availability"}else{"data-availability-blind"})
    if named{sect("Crédits des illustrations","image-credits")}
  }
  let manual-notes()=if available("bib_manual") or available("notes") or available("endnotes"){
    footnote([#if available("notes"){s("notes")} #if available("endnotes"){s("endnotes")} #if available("bib_manual"){s("bib_manual")}])
  }

  if mode=="title"{
    utility();capture(source(),source-only:true);deferred(image,captions:true)
  }else if mode=="supplement"{
    title-block();if named{identity(bio:false)};s("supplement")
  }else if mode in ("figures","tables","captions"){
    capture(source(),source-only:true);deferred(if mode=="tables"{table}else{image},artwork:mode=="figures",captions:mode=="captions");if named and mode=="captions"{sect("Crédits des illustrations","image-credits")}
  }else{
    title-block();if named and mode=="manuscript"{identity(bio:false)}
    count-chars();capture(display-content());capture(appendix());manual-notes()
    if mode=="complete"{pagebreak(weak:true);utility();deferred(image,captions:true);deferred(image,artwork:true);sect("Documents complémentaires","supplement")}
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let viewpoint=g("article_type",d:"research")=="viewpoint"
  let sz=10pt
  let leading=1.5pt
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:g("title"),author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:1.6cm,y:2cm),numbering:none)
  set text(font:latin-serif,size:sz,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:leading,spacing:11.5pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(font:latin-serif,size:10pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt,leading:leading,spacing:8.7pt)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"regular",style:"normal")
  let plain-section=state("thm-plain-section",false)
  show heading.where(level:1):h=>{
    let plain=h.body in ([Introduction],[INTRODUCTION],[Conclusion],[CONCLUSION],[Conclusions],[CONCLUSIONS])
    plain-section.update(plain)
    block(width:100%,above:23pt,below:6pt,sticky:true,align(left,strong([
      #if h.numbering!=none and not plain{context counter(heading).display(h.numbering);[ ]}#upper(h.body)
    ])))
    if plain and h.numbering!=none{counter(heading).update(n=>calc.max(0,n - 1))}
  }
  show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)):h=>context{
    if plain-section.get() and h.numbering!=none{block(width:100%,above:12pt,below:6pt,sticky:true,h.body)}else{h}
  }
  show heading.where(level:1):set text(size:10pt)
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set figure(gap:8pt)
  set figure.caption(separator:[: ])
  set figure.caption(position:top)
  show figure.caption:set text(size:10pt,weight:"bold")
  show figure.caption:c=>block(width:100%,sticky:true,align(left,strong([
    #if c.numbering!=none{[#c.supplement #context c.counter.display(c.numbering): ];}#c.body
  ])))
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:leading,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:leading,spacing:8.7pt)
  show raw.where(block:true):oni-raw-block
  let sect(label,key)=if available(key){heading(numbering:none,label);s(key);parbreak()}
  let title-block(t:g("title"))=if has(t){block(width:100%,below:12pt,sticky:true,align(left,text(font:latin-sans,size:14pt,weight:"bold",upper(t))))}
  let identity(bio:true)={
    if not named{return}
    set text(size:8pt)
    set par(first-line-indent:0pt,leading:1.2pt,spacing:3pt,justify:false)
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let selected=authors.filter(a=>a.at("corresponding",default:false))
    let fallback=authors.find(a=>has(a.at("email",default:"")))
    if selected.len()==0 and fallback!=none{selected=(fallback,)}
    for a in authors{
      block(strong(a.name))
      if a in selected{block([Corresponding author])}
      if units(a).len()>0{block(units(a).join("; "))}
      for (lab,key) in (("ORCID","orcid"),("Department","department"),("Country","country"),("Position","position"),("E-mail","email"),("Address","address"),("Telephone","phone")){
        let x=a.at(key,default:"")
        if has(x){block([#lab: #x])}
      }
      v(5pt)
    }
    if bio{sect("Author titles and positions","author-positions");sect("Author note","author-note");sect("Social media","social-media");sect("Present address","present-address")}
  }
  let contributors()=if named and available("author-bios"){heading(numbering:none)[Author biographies];s("author-bios");parbreak()}
  let abstract-block()={
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:1.35pt,spacing:8pt,justify:true)
    let fields=(("Purpose","purpose"),("Methodology/Design/Approach","methodology"),("Findings","findings"),("Originality of the research","originality"))
    if not viewpoint or available("abstract") or fields.any(p=>has(g(p.at(1)))){
      block(strong[Abstract])
      for (lab,k) in fields{if not viewpoint or has(g(k)){block([#emph(lab) – #g(k)])}}
      if available("abstract"){s("abstract");parbreak()}
    }
    if meta.keywords_list.len()>0{block([#strong[Keywords] #meta.keywords_list.join("; ")])}
  }
  let front()={
    title-block()
    if named and not viewpoint{grid(columns:(29%,1fr),column-gutter:8pt,align:top,identity(),abstract-block())}
    else if named{identity();if available("abstract") or meta.keywords_list.len()>0{abstract-block()}}
    else{abstract-block()}
  }
  let declarations()={
    let k(base)=if named{base}else{base+"-blind"}
    sect("CRediT roles",k("author-contributions"))
    sect("Disclosure statement",k("conflicts"))
    if named{sect("Funding","funding")}
    sect("Data availability statement",k("data-availability"))
    sect("Ethics statement",k("ethics"))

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
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:8pt,leading:1.2pt,entry-spacing:0pt,hanging-indent:1.27cm)}
    else{s("bib_manual")}
  }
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
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0 {heading(level:1,[Appendix])}
        pieces.slice(start,end).join()
      }
    }
  }
  let endnotes(manual:true)=if manual and (available("notes") or available("endnotes")){heading(numbering:none)[Notes];s("notes");s("endnotes")}
  let table-body(body)=context{
    let owner=here()
    let c=counter("sap-table-note")
    c.update(0)
    {
      show footnote:f=>context{c.step();context{let mark=numbering("a",c.get().first());[#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<sort-note>#super(mark)]}}
      body
    }
    context for e in query(<sort-note>).map(m=>m.value).filter(e=>e.owner==owner){block(width:100%,above:4pt,[#super(e.mark) #e.body])}
  }
  show footnote.entry:e=>context{if not query(<sort-note>).any(m=>m.value.loc==e.note.location()){e}}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:());if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let alts=graphic-alt(original).filter(v=>has(v) and v!=number-text(title))
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:alts.join("; ")))<sort-art>])
        if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement #n#text(" about here")]))}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:""))<sort-art>]);if not source-only{block(align(center,[#text("Table about here")]))}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>{pdf.artifact([#metadata(f.location())<sort-hidden-body-note>]);[]}
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let display-content()={body-with-ai();s("tables");s("figures")}
  let deferred(kind,captions:false,artwork:false)=context{
    let entries=query(<sort-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions and entries.len()>0{if mode!="captions"{pagebreak(weak:true)};heading(numbering:none)[Figure captions]}
    for (i,r) in entries.enumerate(){
      if not captions and ((i==0 and mode not in ("figures","tables","captions")) or i>0){pagebreak(weak:true)}
      let cap=if r.n!=none{block(width:100%,sticky:true,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{table-body(cap);table-body(r.body)}
      else if captions{cap;if has(r.alt){block([Alt Text: #r.alt])}}
      else if artwork{oni-figure(r.body,kind:image,caption:none);cap}
      if kind==table or captions or artwork{
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        r.footnotes
      }
    }
    
  }
  let source()={display-content();appendix()}
  if mode=="title"{front();contributors();if named{sect("Acknowledgements","acknowledgements")};declarations();sect("Declaration of generative AI and AI-assisted technologies in the writing process",if named{"ai-declaration"}else{"ai-declaration-blind"})}
  else if mode=="cover"{title-block(t:[Cover letter]);title-block();identity();s(if named{"cover-letter"}else{"cover-letter-blind"})}
  else if mode=="supplement"{
    title-block();block([Tourism and Hospitality Management — Supplementary material]);identity(bio:false)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplement");endnotes();refs()
  }
  else if mode in ("figures","tables","captions"){
    capture(source(),source-only:true)
    deferred(if mode=="tables"{table}else{image},artwork:mode!="captions",captions:mode=="captions");endnotes(manual:false)
  }else{
    front()
    v(12pt)
    display-content()
    endnotes()
    if named{sect("Acknowledgements","acknowledgements")}
    declarations()
    sect("Declaration of generative AI and AI-assisted technologies in the writing process",if named{"ai-declaration"}else{"ai-declaration-blind"})
    refs()
    contributors()
    appendix()
    if mode=="complete"{sect("Supplementary material","supplement");sect("Cover letter",if named{"cover-letter"}else{"cover-letter-blind"})}
    else{
      
      
    }
  }
}

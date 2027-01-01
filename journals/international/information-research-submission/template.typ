#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:65.2pt))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  
  let leading=2.8pt
  let green=rgb("#355646")
  let ir-font=("Lora",..latin-serif)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:g("title"),author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:85.05pt,bottom:92.15pt,x:70.9pt),numbering:"1",number-align:bottom+center,footer:context move(dy:-10pt,align(center,{set text(font:ir-font,size:10pt);emph[Information Research];v(6pt);counter(page).display()})))
  set text(font:ir-font,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:leading,spacing:10.8pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:600,fill:green)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:2pt,below:0pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt,leading:leading,spacing:8.7pt)
  show heading.where(level:2):set text(size:10pt,weight:600)
  show heading.where(level:3):set text(size:10pt,weight:600)
  show heading.where(level:1):set align(left)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set figure(gap:8pt)
  set figure.caption(position:bottom,separator:[. ])
  show figure.caption:it=>block(width:100%,sticky:true,align(center,{set text(size:9pt,weight:"regular");if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering).]);[ ]};it.body}))
  set table(align:left+horizon,inset:4pt,fill:(x,y)=>if y==0{black}else{none},stroke:1pt)
  show table.cell:set text(size:9pt)
  show table.cell.where(y:0):set text(fill:white,weight:"bold")
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:leading,spacing:8.7pt)
  show raw.where(block:true):oni-raw-block
  let sect(label,key)=if available(key){heading(numbering:none,label);s(key);parbreak()}
  let title-block(t:g("title"))=if has(t){block(width:100%,below:12pt,sticky:true,align(center,text(size:20pt,weight:600,fill:green,t)))}
  let identity(bio:true)={
    if not named{return}
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let all=authors.map(units).flatten().dedup()
    if authors.len()>0{
      block(width:100%,align(center,authors.map(a=>[#text(size:10pt,style:"italic",a.name)#if units(a).len()>0{super(units(a).map(u=>str(all.position(v=>v==u)+1)).join(","))}]).join(linebreak())))
      for (i,u) in all.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      if selected.len()==0 and fallback!=none{selected=(fallback,)}
      for a in selected{if has(a.at("email",default:"")){block(width:100%,align(center,[Correspondence: #a.name; #a.email]))}}
      for a in authors{if has(a.at("orcid",default:"")){block(width:100%,align(center,[ORCID: #a.name — #a.orcid]))};if has(a.at("address",default:"")){block(width:100%,align(center,[#a.name: #a.address]))};if has(a.at("phone",default:"")){block(width:100%,align(center,[#a.name — Telephone: #a.phone]))}}
    }
    if bio{sect("Author note","author-note");sect("Social media","social-media");sect("Present address","present-address")}
  }
  let contributors()=if named and available("author-bios"){heading(numbering:none)[About the author(s)];s("author-bios");parbreak()}
  let word-count()=if has(g("word_count")){block([Word count: #g("word_count")])}
  let mark()={pdf.artifact(place(top+center,dy:-49.6pt,image("journal-logo.png",width:68pt)));pdf.artifact(place(top+right,dy:8pt,text(size:10pt,[ISSN (Online) 1368-1613])));v(56pt)}
  let front()={
    if has(g("title")){block(width:100%,below:12pt,sticky:true,align(center,text(size:20pt,weight:600,fill:green,g("title"))))};identity()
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
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:leading,entry-spacing:10.8pt,hanging-indent:0pt)}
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
  // This journal does not accept footnotes; inline author text is retained.
  show footnote:f=>[ (#f.body)]
  show footnote.entry:none
  let endnotes(manual:true)=if manual{s("endnotes");s("notes")}
  let table-body(body)=context{
    let owner=here()
    let c=counter("sap-table-note")
    c.update(0)
    {
      show footnote:f=>context{c.step();context{let mark=numbering("a",c.get().first());[#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<ir-note>#super(mark)]}}
      body
    }
    context for e in query(<ir-note>).map(m=>m.value).filter(e=>e.owner==owner){block(width:100%,above:4pt,[#super(e.mark) #e.body])}
  }
  show footnote.entry:e=>context{if not query(<ir-note>).any(m=>m.value.loc==e.note.location()){e}}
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
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:alts.join("; ")))<ir-art>])
        if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement #n#text(" about here")]))}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:""))<ir-art>]);if not source-only{block(align(center,[#text("Table about here")]))}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>{pdf.artifact([#metadata(f.location())<ir-hidden-body-note>]);[]}
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let display-content()={body-with-ai();s("tables");s("figures")}
  let deferred(kind,captions:false,artwork:false)=context{
    let entries=query(<ir-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions and entries.len()>0{if mode!="captions"{pagebreak(weak:true)};heading(numbering:none)[Figure captions]}
    for (i,r) in entries.enumerate(){
      if not captions and ((i==0 and mode not in ("figures","tables","captions")) or i>0){pagebreak(weak:true)}
      let cap=if r.n!=none{block(width:100%,sticky:true,align(center,text(size:9pt,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])))}
      if kind==table{table-body(r.body);table-body(cap)}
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
  if mode=="title"{mark();front();word-count();contributors();if named{sect("Acknowledgements","acknowledgements")};declarations();sect("AI statement",if named{"ai-declaration"}else{"ai-declaration-blind"})}
  else if mode=="cover"{title-block(t:[Cover letter]);title-block();identity();s(if named{"cover-letter"}else{"cover-letter-blind"})}
  else if mode=="supplement"{
    title-block();block([Information Research — Supplementary material]);identity(bio:false)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplement");endnotes();refs()
  }
  else if mode in ("figures","tables","captions"){
    capture(source(),source-only:true)
    deferred(if mode=="tables"{table}else{image},artwork:mode!="captions",captions:mode=="captions");endnotes(manual:false)
  }else{
    mark();if named{front()}else{title-block()};word-count()
    let labels=(("abstract-introduction","Introduction"),("abstract-methods","Method"),("abstract-analysis","Analysis"),("abstract-results","Results"),("abstract-conclusion","Conclusion"))
    if available("abstract") or labels.any(v=>available(v.first())) {
      block(inset:(x:34pt),{
        heading(numbering:none)[Abstract]
        set par(first-line-indent:0pt,leading:3pt,spacing:10.8pt,justify:true)
        if available("abstract"){s("abstract");parbreak()}
        if labels.any(v=>available(v.first())) {for (key,label) in labels{block([#strong(label+".") #s(key)])}}
      })
    }
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,[#emph[Keywords:] #meta.keywords_list.join("; ")])}

    
    display-content()
    endnotes()
    if named{sect("Acknowledgements","acknowledgements")}
    declarations()
    sect("AI statement",if named{"ai-declaration"}else{"ai-declaration-blind"})
    contributors()
    refs()
    appendix()
    if mode=="complete"{sect("Supplementary material","supplement");sect("Cover letter",if named{"cover-letter"}else{"cover-letter-blind"})}
    else{
      
      
    }
  }
}

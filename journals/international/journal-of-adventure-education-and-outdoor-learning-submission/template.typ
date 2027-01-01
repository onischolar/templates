#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:g("title"),author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:3cm,y:1in),number-align:bottom+right,footer:context{set text(size:11pt);align(right,str(counter(page).get().first()))})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:.5in,leading:15.6pt,spacing:12pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:18pt,below:8pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:1):set align(left)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set figure(gap:8pt)
  set figure.caption(separator:[: ])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("jaeol-endnote").step()
    context{
      let n=counter("jaeol-endnote").get().first()
      [#super(link(label("jaeol-endnote-"+str(n)),str(n)))#metadata((n:n,loc:f.location(),body:f.body))<jaeol-endnote>]
    }
  }
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:4pt)
  show raw.where(block:true):oni-raw-block
  let sect(label,key)=if available(key){heading(numbering:none,label);s(key);parbreak()}
  let title-block(t:g("title"))=if has(t){block(width:100%,below:12pt,sticky:true,align(left,text(size:14pt,weight:"bold",t)))}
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
      for a in selected{if has(a.at("email",default:"")){block(width:100%,align(center,[Correspondence: #a.name; #a.email]))}}
      for a in authors{if has(a.at("orcid",default:"")){block(width:100%,align(center,[ORCID: #a.name — #a.orcid]))};if has(a.at("address",default:"")){block(width:100%,align(center,[#a.name: #a.address]))};if has(a.at("phone",default:"")){block(width:100%,align(center,[#a.name — Telephone: #a.phone]))}}
    }
    if bio{sect("Author note","author-note");sect("Social media","social-media");sect("Present address","present-address")}
  }
  let contributors()=if named and available("author-bios"){heading(numbering:none)[Notes on contributors];s("author-bios");parbreak()}
  let word-count()=if has(g("word_count")){block([Word count: #g("word_count")])}
  let front()={
    title-block();identity();contributors();word-count()
  }
  let declarations()={

    
    let key=if named{"conflicts"}else{"conflicts-blind"}
    sect("Author contributions",if named{"author-contributions"}else{"author-contributions-blind"});sect("Preregistration",if named{"preregistration"}else{"preregistration-blind"});if available(key){sect("Disclosure statement",key)}
    for (label,k) in (("Ethics","ethics"),("Data availability statement","data-availability")){sect(label,if named{k}else{k+"-blind"})}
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
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:0pt,hanging-indent:.5in)}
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
        show heading.where(level:1): h=>block(width:100%,above:18pt,below:8pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0 {heading(level:1,[Appendix])}
        pieces.slice(start,end).join()
      }
    }
  }
  let table-body(body)=context{
    let owner=here()
    let c=counter("jaeol-table-note")
    c.update(0)
    {
      show footnote:f=>context{c.step();context{let mark=numbering("a",c.get().first());[#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<jaeol-note>#super(mark)]}}
      body
    }
    context for e in query(<jaeol-note>).map(m=>m.value).filter(e=>e.owner==owner){block(width:100%,above:4pt,[#super(e.mark) #e.body])}
  }
  show footnote.entry:e=>context{if not query(<jaeol-note>).any(m=>m.value.loc==e.note.location()) and not query(<jaeol-endnote>).any(m=>m.value.loc==e.note.location()) and not query(<jaeol-hidden-note>).any(m=>m.value==e.note.location()){e}}
  let capture(body,source-only:false,markers:true)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<jaeol-art>])
        if not source-only and markers{block(width:100%,above:6pt,below:6pt,align(center,[#text("<Insert ")#f.supplement #n#text(">")]))}
      }else if not source-only{f}
    }
    show table:t=>pdf.artifact({[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<jaeol-art>];if not source-only and markers{block(align(center,[#text("<Insert Table>")]))}})
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>{pdf.artifact([#metadata(f.location())<jaeol-hidden-note>]);[]}
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let display-content()={body-with-ai();s("tables");s("figures")}
  let deferred(kind,captions:false,artwork:false)=context{
    let entries=query(<jaeol-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions and entries.len()>0{if mode not in ("figures","tables","captions"){pagebreak(weak:true)};heading(numbering:none)[Figure captions]}
    for (i,r) in entries.enumerate(){
      if not captions and ((i==0 and mode not in ("figures","tables","captions")) or i>0){pagebreak(weak:true)}
      let cap=if r.n!=none{block(width:100%,sticky:true,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{table-body(cap);table-body(r.body)}
      else if captions{cap}
      else if artwork{oni-figure(r.body,kind:image,caption:none);if mode=="complete"{if r.n!=none{block([#r.supplement #r.n])}}else{cap}}
      if kind==table or captions or (artwork and mode!="complete"){
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        r.footnotes
      }
    }
    
  }
  let endnotes()=context{
    let rows=query(<jaeol-endnote>).map(x=>x.value)
    if rows.len()>0{
      pagebreak(weak:true)
      heading(numbering:none)[Notes]
      for r in rows{[#block(width:100%,above:6pt,[#r.n. #r.body])#label("jaeol-endnote-"+str(r.n))]}
    }
  }
  let source()={display-content();appendix()}
  if mode=="title"{front();if named{sect("Acknowledgements","acknowledgements");sect("Funding","funding")};declarations();sect("AI declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})}
  else if mode=="cover"{title-block(t:[Cover letter]);title-block();identity();s(if named{"cover-letter"}else{"cover-letter-blind"})}
  else if mode=="supplement"{
    title-block();block([Journal of Adventure Education and Outdoor Learning — Supplementary material]);identity(bio:false)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplement");refs()
  }
  else if mode in ("figures","tables","captions"){
    capture(source(),source-only:true)
    deferred(if mode=="tables"{table}else{image},artwork:mode!="captions",captions:mode=="captions")
  }else{
    if named{front();pagebreak(weak:true)}
    title-block()
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if available("abstract"){pagebreak(weak:true)}
    capture(body-with-ai())
    capture(s("tables"),markers:false)
    capture(s("figures"),markers:false)
    if named{sect("Acknowledgements","acknowledgements")}
    declarations()
    if named{sect("Funding","funding")}
    sect("AI declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})
    refs()
    capture(appendix())
    deferred(table)
    if mode=="complete"{deferred(image,artwork:true)}
    deferred(image,captions:true)
    endnotes()
    if mode=="complete"{sect("Supplementary material","supplement");sect("Cover letter",if named{"cover-letter"}else{"cover-letter-blind"})}
    else{
      
      
    }
  }
}

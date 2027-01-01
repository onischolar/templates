#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let cim=g("target_journal",d:"ija")=="cim"
  let journal=if cim{"Creativity and Innovation Management"}else{"International Journal of Auditing"}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:g("title"),author:authors.map(a=>a.name))
  let candidate=if has(g("short_title")){g("short_title")}else{g("title")}
  let words=candidate.split(" ")
  let cut=range(1,words.len()+1).find(i=>words.slice(0,i).join(" ").len()>=40)
  let clipped=words.slice(0,if cut==none{words.len()}else{cut - 1}).join(" ")
  let short-head=upper(clipped)
  set page(paper:"a4",margin:1in,header:context{
    set text(font:latin-serif,size:12pt)
    set par(first-line-indent:0pt)
    [#short-head#h(1fr)#counter(page).display("1")]
  })
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:.5in,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:18pt,below:8pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:1):set align(center)
  show heading.where(level:4):set text(weight:"bold")
  show heading.where(level:5):set text(weight:"bold",style:"italic")
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:4pt)
  show raw.where(block:true):oni-raw-block
  let sect(label,key)=if available(key){heading(numbering:none,label);s(key);parbreak()}
  let title-block(t:g("title"))=if has(t){block(width:100%,below:12pt,sticky:true,align(center,text(size:12pt,weight:"bold",t)))}
  let identity(bio:true)={
    if not named{return}
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let all=authors.map(units).flatten().dedup()
    if authors.len()>0{
      block(width:100%,align(center,authors.map(a=>[#text(size:12pt,weight:"bold",a.name)#if units(a).len()>0{super(units(a).map(u=>str(all.position(v=>v==u)+1)).join(","))}]).join([, ])))
      for (i,u) in all.enumerate(){block(width:100%,align(center,strong([#super(str(i+1)) #u])))}
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      if selected.len()==0 and fallback!=none{selected=(fallback,)}
      for a in selected{if has(a.at("email",default:"")){block(align(center,[Correspondence: #a.name; #a.email]))}}
      for a in authors{if has(a.at("orcid",default:"")){block(align(center,[ORCID: #a.name — #a.orcid]))}}
    }
    if bio{sect("Author note","author-note");sect("Author biographies","author-bios");if available("present-address"){block([Present address#footnote(s("present-address"))])}}
  }
  let word-count()=if has(g("short_title")){block([Running title: #g("short_title")])}
  let front()={
    title-block();identity();word-count();
  }
  let declarations()={

    
    let key=if named{"conflicts"}else{"conflicts-blind"}
    if available(key){sect("Conflict of interest",key)}
    for (label,k) in (("Ethics approval","ethics"),("Informed consent","consent"),("Data availability statement","data-availability"),("Permission to reproduce material","reproduction-permission")){sect(label,if named{k}else{k+"-blind"})}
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
    let c=counter("ija-table-note")
    c.update(0)
    {
      show footnote:f=>context{c.step();context{let mark=numbering("a",c.get().first());[#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<ija-note>#super(mark)]}}
      body
    }
    context for e in query(<ija-note>).map(m=>m.value).filter(e=>e.owner==owner){block(width:100%,above:4pt,[#super(e.mark) #e.body])}
  }
  show footnote.entry:e=>context{if not query(<ija-note>).any(m=>m.value.loc==e.note.location()){e}}
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<ija-art>])
        if not source-only{block(width:100%,above:8pt,below:8pt,[\[Insert #f.supplement#if n!=none{[ #n]} around here\]])}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<ija-art>]);if not source-only{block(width:100%,above:8pt,below:8pt,[\[Insert table around here\]])}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let display-content()={oni-run-in-headings(body-with-ai(),levels:(4,5));s("tables");s("figures")}
  let deferred(kind,captions:false,artwork:false)=context{
    let entries=query(<ija-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions and entries.len()>0{heading(numbering:none)[Figure captions]}
    for (i,r) in entries.enumerate(){
      if not captions and ((i==0 and mode not in ("figures","tables","captions")) or i>0){pagebreak(weak:true)}
      let cap=if r.n!=none{block(width:100%,sticky:true,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{table-body(cap);table-body(r.body)}
      else if captions{cap}
      else if artwork{cap;oni-figure(r.body,kind:image,caption:none)}
      if kind==table or captions or artwork{
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        r.footnotes
      }
    }
    
  }
  let source()={display-content()}
  if mode=="title"{front();if named{if available("acknowledgements") or available("funding"){heading(numbering:none)[Acknowledgements];if available("acknowledgements"){s("acknowledgements");parbreak()};if available("funding"){s("funding");parbreak()}}};declarations();sect("AI declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})}
  else if mode=="cover"{title-block(t:[Cover letter]);title-block();identity();s(if named{"cover-letter"}else{"cover-letter-blind"})}
  else if mode=="appendix"{title-block();block([#journal — Appendices]);identity(bio:false);appendix();refs()}
  else if mode=="supplement"{
    title-block();block([#journal — Supplementary material]);identity(bio:false)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplement");refs()
  }
  else if mode in ("figures","tables","captions"){
    show footnote.entry:none
    capture(source(),source-only:true)
    deferred(if mode=="tables"{table}else{image},artwork:mode!="captions",captions:mode=="captions")
  }else{
    front()
    if named and available("body"){pagebreak(weak:true);title-block()}
    if available("abstract"){heading(numbering:none)[Abstract];{set par(first-line-indent:0pt);s("abstract")};parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,[#strong(emph[Keywords:]) #meta.keywords_list.join(", ")])}
    if has(g("practitioner_points")){heading(numbering:none)[Practitioner Points];for point in g("practitioner_points").split("\n").filter(has){list([#point])}}
    if mode=="revision" and not cim{capture(display-content())}else{display-content()}
    if named{if available("acknowledgements") or available("funding"){heading(numbering:none)[Acknowledgements];if available("acknowledgements"){s("acknowledgements");parbreak()};if available("funding"){s("funding");parbreak()}}}
    declarations()
    sect("AI declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})
    refs()
    if mode=="complete"{appendix();sect("Supplementary material","supplement");sect("Cover letter",if named{"cover-letter"}else{"cover-letter-blind"})}
    else{
      if available("appendix"){block([Appendices are supplied separately.])}
      if available("supplement"){block([Supplementary material is supplied separately.])}
      if mode=="revision" and not cim{deferred(image,captions:true)}
      if available(if named{"cover-letter"}else{"cover-letter-blind"}){block([The cover letter accompanies the manuscript separately.])}
    }
  }
}

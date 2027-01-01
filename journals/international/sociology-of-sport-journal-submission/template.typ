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
  set page(paper:"us-letter",margin:1in,numbering:none,header:context pdf.artifact([#if has(g("short_title")){upper(g("short_title"))} #h(1fr) #counter(page).display("1")]))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:18pt,below:8pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:1):set align(center)
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:4pt)
  show raw.where(block:true):oni-raw-block
  let sect(label,key)=if available(key){heading(numbering:none,label);s(key);parbreak()}
  let title-block(t:g("title"))=if has(t){block(width:100%,below:12pt,sticky:true,align(center,strong(t)))}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let identity(bio:true)={
    if not named{return}
    let selected=authors.filter(a=>a.at("corresponding",default:false))
    let fallback=authors.find(a=>has(a.at("email",default:"")))
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      if has(aff(a)){block(aff(a))}
      for (label,value) in (("E-mail",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Location",a.at("location",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:""))){
        if has(value){block([#label: #value])}
      }
      if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
      if a in selected or (selected.len()==0 and a==fallback){block([Corresponding author])}
    }
    if has(g("proof_address")){block([Proof contact address: #g("proof_address")])}
    if has(g("proof_phone")){block([Proof contact telephone: #g("proof_phone")])}
    if bio{sect("Author note","author-note")}
  }
  let word-count()=if has(g("word_count")){block([Word count: #g("word_count")])}
  let date-line()=if has(g("submission_date")){block(width:100%,align(center,g("submission_date")))}
  let front()={title-block();identity();word-count();date-line();if has(g("short_title")){block([Running head: #g("short_title")])}}
  let declarations()={
    if named{sect("Acknowledgements","acknowledgements");sect("Funding","funding")}
    
    let key=if named{"conflicts"}else{"conflicts-blind"}
    if available(key){sect("Conflict of interest",key)}
    for (label,k) in (("Ethics","ethics"),("Data availability statement","data-availability")){sect(label,if named{k}else{k+"-blind"})}
  }
  let body-with-ai()={
    let b=s("body")
    let key=if named{"ai-methods"}else{"ai-methods-blind"}
    if not available(key){return oni-run-in-headings(b,levels:(4,5))}
    let raw=oni-run-in-headings(b,levels:(4,5))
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
  let appendix()=if available("appendix"){
    pagebreak(weak:true)
    let b=s("appendix")
    let bits=b.at("children",default:(b,))
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    if cuts.len()==0{heading(numbering:none)[Appendix A];b}
    else{
      for i in range(cuts.len()){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let stop=cuts.at(i+1,default:bits.len())
        {
          set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #h.body]))
          bits.slice(start,stop).join()
        }
      }
    }
  }
  let table-body(body)=context{
    let owner=here()
    let c=counter("ssj-table-note")
    c.update(0)
    {
      show footnote:f=>context{c.step();context{let mark=numbering("a",c.get().first());[#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<ssj-note>#super(mark)]}}
      body
    }
    context for e in query(<ssj-note>).map(m=>m.value).filter(e=>e.owner==owner){block(width:100%,above:4pt,[#super(e.mark) #e.body])}
  }
  show footnote.entry:e=>context{if not query(<ssj-note>).any(m=>m.value.loc==e.note.location()){e}}
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<ssj-art>])
        if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n near here.])}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<ssj-art>])}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let display-content()={body-with-ai();s("tables");s("figures")}
  let deferred(kind,captions:false,artwork:false)=context{
    let entries=query(<ssj-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions and entries.len()>0{heading(numbering:none)[Figure captions]}
    for (i,r) in entries.enumerate(){
      if (not captions and (kind==table or artwork)) and (i>0 or mode!="figures" and mode!="tables"){pagebreak(weak:true)}
      let cap=if r.n!=none{block(width:100%,sticky:true,[#strong[#r.supplement #r.n]#linebreak()#if r.title!=none{emph(r.title)}])}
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
  let declarations-blind()={
    if not named{sect("Conflict of interest","conflicts-blind");sect("Ethics","ethics-blind");sect("Data availability","data-availability-blind");sect("AI use","ai-declaration-blind")}
  }
  let source()={display-content();appendix()}
  if mode=="title"{front();declarations();sect("AI declaration","ai-declaration")}
  else if mode=="cover"{title-block(t:[Cover letter]);front();s(if named{"cover-letter"}else{"cover-letter-blind"})}
  else if mode=="supplement"{title-block();block([Sociology of Sport Journal — Supplementary material]);identity(bio:false);s("supplement");refs()}
  else if mode in ("figures","tables"){
    capture(source(),source-only:true)
    deferred(if mode=="figures"{image}else{table},artwork:true)
  }else{
    if named{front();if available("body") or available("abstract"){pagebreak(weak:true);title-block();date-line()}}
    else{title-block();date-line()}
    if available("abstract"){heading(numbering:none)[Abstract];{set par(first-line-indent:0pt);s("abstract")};parbreak()}
    else if available("body"){heading(numbering:none)[Abstract]}
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[Keywords: #meta.keywords_list.join("; ")])}
    if available("body"){pagebreak(weak:true);title-block()}
    capture(display-content())
    if named{declarations();sect("AI declaration","ai-declaration")}else{declarations-blind()}
    capture(appendix())
    refs()
    deferred(table);deferred(image,artwork:true)
    if mode=="complete"{sect("Supplementary material","supplement");sect("Cover letter",if named{"cover-letter"}else{"cover-letter-blind"})}
    else{
      if available("supplement"){block([Supplementary material is supplied separately.])}
      if available(if named{"cover-letter"}else{"cover-letter-blind"}){block([The cover letter accompanies the manuscript separately.])}
    }
  }
}

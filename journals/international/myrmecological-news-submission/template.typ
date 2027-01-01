#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:70.85pt,right:70.85pt,top:70.85pt,bottom:56.7pt),numbering:"1",number-align:bottom+right)
  set text(font:latin-sans,size:11pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:1.65pt,spacing:12.65pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:if g("line_numbers",d:true){"1"}else{none},numbering-scope:"document")
  show footnote:f=>[ (#f.body)]
  show footnote.entry:none
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:20.7pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"normal")
  show heading.where(level:3):set text(weight:"regular",style:"normal")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  show figure.caption:c=>block(width:100%,sticky:true,align(left,[
    #if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);[ ]}
    #c.body
  ]))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<myrm-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("myrm-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<myrm-table-note>#super(mark)]
        }
      }
      body
    }
    context{
      let entries=query(<myrm-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in entries{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
      if entries.len()>0{counter(footnote).update(n=>n - entries.len())}
    }
  }

  let artwork(p)=if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let article=g("article_type",d:"original")
  let title-block()=if has(meta.title){block(width:100%,below:12.65pt,sticky:true,meta.title)}
  let addresses()=if named{
    let selected=authors.filter(a=>a.at("corresponding",default:false))
    let fallback=authors.find(a=>has(a.at("email",default:"")))
    for a in authors{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      block([#a.name#if a in selected or (selected.len()==0 and a==fallback){[ (contact author)]}, #units.join(", ")#if has(a.at("email",default:"")){[. E-mail: #a.email]}])
    }
  }
  let names()=if named{block(authors.map(a=>a.name).join(", "))}
  let front()={
    strong(if article=="review"{"Review Article"}else if article=="focus"{"Focus"}else if article=="forum"{"Forum"}else{"Original Article"});parbreak()
    strong[Title];parbreak();title-block()
    if named{strong[Name(s) of author(s)];parbreak();names()}
    if meta.keywords_list.len()>0{block([*Key words:* #meta.keywords_list.join(", ")])}
    if named{block(strong[Address(es) of author(s)]);addresses()}
    context {
      let all=query(<myrm-art>).map(x=>x.value)
      block([Number of pages: #counter(page).final().first()])
      block([Number of figures: #all.filter(x=>x.kind==image).len()])
      block([Number of tables: #all.filter(x=>x.kind==table).len()])
    }
    pagebreak(weak:true)
  }
  let abstract()={
    title-block();names()
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract")}
    if meta.keywords_list.len()>0{block([*Key words:* #meta.keywords_list.join(", ")])}
    addresses()
  }
  let declarations()={
    if named{sect("Acknowledgements","acknowledgements")}
    heading(numbering:none)[AI declaration]
    s(if named{"ai-declaration"}else{"ai-declaration-blind"})
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:0pt,hanging-indent:0pt)}else{s("bib_manual")}
  }
  let bare-content(input)={
    if not has(input){return}
    if mode not in ("main","complete"){return input}
    let bits=input.at("children",default:(input,))
    for x in bits{
      if x.func()==table{
        pdf.artifact([#metadata((kind:table,n:none,body:x,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<myrm-art>])
        
      }else{x}
    }
  }
  let source()={
    oni-run-in-headings(bare-content(s("body")),levels:(4,5))
    bare-content(s("figures"));bare-content(s("tables"))

  }
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<myrm-art>])
        if not source-only{}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<myrm-art>]);}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none;show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let independent-table(body)=context{
    let start=here()
    counter("myrm-independent-note").update(0)
    {
      show footnote:f=>{
        counter("myrm-independent-note").step()
        context{let mark=numbering("a",counter("myrm-independent-note").get().first());[#super(mark)#metadata((mark:mark,body:f.body))<myrm-independent-note>]}
      }
      body
    }
    context{
      for m in query(selector(<myrm-independent-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
    }
  }
  let captions()=context{
    let rec=query(<myrm-art>).map(m=>m.value)
    if rec.any(r=>r.title!=none) or available("figure-legends") or available("table-legends"){
      heading(numbering:none)[Table and figure captions]
      for r in rec.sorted(key:r=>if r.kind==table{0}else{1}){
        if r.title!=none{block([#r.supplement #if r.n!=none{r.n}: #r.title])}
      }
      s("table-legends");s("figure-legends")
    }
  }
  let separate-artwork()=context{
    for r in query(<myrm-art>).map(m=>m.value).sorted(key:r=>if r.kind==table{0}else{1}){
      pagebreak(weak:true)
      if r.n!=none{block([#r.supplement #r.n:])}
      r.body
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
  }
  let supplement()={
    title-block();heading(numbering:none)[Digital supplementary material]
    set heading(numbering:"A.1");counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,sticky:true,[Appendix #counter(heading).display(h.numbering). #h.body])
    set figure(numbering:n=>"A"+str(n));counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    s("appendix");s("supplement");s("supplementary-caption")
  }
  if mode=="supplement"{supplement();refs();return}
  front();abstract();capture(source());declarations();refs();captions();separate-artwork()
  if available("appendix") or available("supplement") or available("supplementary-caption"){
    if mode=="complete"{pagebreak(weak:true);supplement()}
    else{block([Appendix, as digital supplementary material to this article, at the journal's web pages.])}
  }
}

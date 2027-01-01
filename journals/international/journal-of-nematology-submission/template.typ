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
  set page(paper:g("paper",d:"us-letter"),margin:1in,numbering:none,header:context align(right,[#if named and has(g("first_surname")){g("first_surname");[ ]}JON #counter(page).display("1")]))
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:.5in,justify:false)
  set par.line(numbering:if g("line_numbers",d:true) and mode!="figures"{"1"}else{none},numbering-scope:"document")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:20.7pt,below:8.7pt,sticky:true)
  show heading.where(level:1):h=>if h.body in ([Introduction],[INTRODUCTION],[introduction]){[]}else{block(width:100%,sticky:true,above:27.6pt,below:15.6pt,align(center,upper(h.body)))}
  show heading.where(level:2):h=>[#emph([#h.body: ])]
  show heading.where(level:3):h=>[#emph(h.body): ]
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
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
  show footnote.entry:e=>context{if not query(<jon-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("jon-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<jon-table-note>#super(mark)]
        }
      }
      body
    }
    context{
      let entries=query(<jon-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in entries{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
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
  let front()={
    let corr=authors.find(a=>a.at("corresponding",default:false));if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    if named and corr!=none{block(width:100%,below:15.6pt,{
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      [#corr.name];linebreak();g("correspondence_address")
      if has(g("correspondence_phone")){linebreak();[Phone: #g("correspondence_phone")]}
      if has(g("correspondence_fax")){linebreak();[Fax: #g("correspondence_fax")]}
      if has(corr.at("email",default:"")){linebreak();corr.email}
    })}
    block(width:100%,sticky:true,align(center,meta.title))
    if named{
      let units=authors.map(a=>a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has)).flatten().dedup()
      block(width:100%,align(center, authors.map(a=>{let own=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has);[#a.name#if units.len()>1{super(own.map(u=>str(units.position(x=>x==u)+1)).join(","))}]}).join([, ])))
      block([Received for publication.]);for (i,u) in units.enumerate(){block([#if units.len()>1{super(str(i+1))} #u])}
      if available("acknowledgements"){s("acknowledgements")}
      if corr!=none and has(corr.at("email",default:"")){block([E-mail: #corr.email])}
      block([This paper was edited by])
      if has(g("short_title")) or has(g("first_surname")){block([Running Head: #g("short_title"): #emph([#g("first_surname")#if authors.len()==2 and has(g("second_surname")){[ and #g("second_surname")]}else if authors.len()>2{[ et al.]}])])}
    }else if has(g("short_title")){block([Running Head: #g("short_title")])}
    pagebreak(weak:true)
    if available("abstract"){block([#emph[Abstract:] #s("abstract")])}
    if meta.keywords_list.len()>0{block([#emph[Key words:] #meta.keywords_list.sorted().join(", ")])}
    pagebreak(weak:true)
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true);heading(numbering:none)[Literature Cited]
    set par(first-line-indent:(amount:.5in,all:true),hanging-indent:0pt,leading:15.6pt,spacing:15.6pt)
    let entries=slots.at("bib_entries",default:())
    if has("bib_manual"){s("bib_manual")}
    if entries.len()>0{
      for e in entries{
        let body=if e.label==none{e.body}else{[#e.label #e.body]}
        let target=e.at("target",default:none)
        if target==none{par(body)}else{[#par(body)#label(target)]}
      }
    }else if not has("bib_manual") and has("bibliography"){s("bibliography")}
  }
  let bare-content(input)={
    if not has(input){return}
    if mode not in ("main","complete","figures"){return input}
    let bits=input.at("children",default:(input,))
    for x in bits{
      if x.func()==table{
        pdf.artifact([#metadata((kind:table,n:none,body:x,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<jon-art>])
        
      }else{x}
    }
  }
  let source()={
    oni-run-in-headings(bare-content(s("body")),levels:(2,3,4,5));bare-content(s("figures"));bare-content(s("tables"))
    if available("appendix"){{set heading(numbering:"A.1");counter(heading).update(0);show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]));bare-content(s("appendix"))}}
  }
  let capture(body,source-only:false)={
    show footnote:f=>[ (#f.body)]
    show footnote.entry:none
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let figure-body=if p==none{f.body}else{p.body}
        let alt=figure-body.at("alt",default:none)
        let prior=query(selector(heading).before(f.location())).at(-1,default:none)
        let section=if prior==none{[Main text]}else{prior.body}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:alt,section:section))<jon-art>])
        if not source-only and f.kind==image{block([Figure #if n!=none{n} is supplied separately.])}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<jon-art>]);}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none;show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let independent-table(body)=context{
    let start=here()
    counter("homo-independent-note").update(0)
    {
      show footnote:f=>{
        counter("homo-independent-note").step()
        context{let mark=numbering("a",counter("homo-independent-note").get().first());[#super(mark)#metadata((mark:mark,body:f.body))<homo-independent-note>]}
      }
      body
    }
    context{
      for m in query(selector(<homo-independent-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
    }
  }
  let captions()=context{
    let rec=query(<jon-art>).map(m=>m.value).filter(r=>r.kind==image)
    if rec.any(r=>r.title!=none) or available("figure-legends"){
      pagebreak(weak:true);heading(numbering:none)[Legends for Figures]
      for r in rec{if r.title!=none{block([Fig. #if r.n!=none{r.n}. #r.title])}}
      s("figure-legends")
    }
  }
  let endtables()=context{
    let rec=query(<jon-art>).map(m=>m.value).filter(r=>r.kind==table)
    if rec.len()>0{pagebreak(weak:true);heading(numbering:none)[Tables]}
    for (i,r) in rec.enumerate(){
      if i>0{pagebreak(weak:true)}
      if r.title!=none or r.n!=none{block(width:100%,sticky:true,[Table #if r.n!=none{r.n}. #if r.title!=none{r.title}])}
      table-body(r.body)
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
    s("table-legends")
  }
  let figures()=context{
    for (i,r) in query(<jon-art>).map(m=>m.value).filter(r=>r.kind==image).enumerate(){
      if i>0{pagebreak(weak:true)}
      r.body
      if r.title!=none{block([Fig. #if r.n!=none{r.n}. #r.title])}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
  }
  let alttable()=context{
    let rec=query(<jon-art>).map(m=>m.value).filter(r=>r.kind==image)
    if rec.len()>0 or available("alt-text-table"){
      pagebreak(weak:true);heading(numbering:none)[Alt Text Table]
      if available("alt-text-table"){s("alt-text-table")}else{
        set text(size:12pt);set par(first-line-indent:0pt,leading:15.6pt,spacing:0pt)
        let rows=rec.map(r=>{
          let a=r.at("alt",default:none)
          let cap=r.title
          let meaningful=a!=none and a!="" and a!=cap and a!=(if cap==none{""}else{cap.at("text",default:"")})
          (r.at("section",default:[Main text]),if r.n==none{[—]}else{str(r.n)},if cap!=none{cap}else{[]},if meaningful{a}else{[Add meaningful alternative text.]},[])
        }).flatten()
        table(columns:(1fr,.55fr,1.5fr,2fr,1fr),table.header([Section],[Figure no.],[Caption],[Alt text (ca 150 characters)],[Long description (optional)]),..rows)
      }
    }
  }
  if mode=="figures"{show footnote.entry:none;capture(source(),source-only:true);figures();return}
  front();capture(source());refs();endtables();captions()
  if mode=="complete"{pagebreak(weak:true);figures()}
  alttable()
}

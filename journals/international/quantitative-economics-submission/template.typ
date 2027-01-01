#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let avail(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{g("authors",d:())}else{()}
  let roman=("Utopia",)+latin-serif
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let numbers(side,x)=place(top+left,dx:x,dy:114pt,block({
    set text(font:mono-stack,size:8.4pt,top-edge:1em,bottom-edge:0pt)
    grid(columns:14pt,rows:18.7pt,align:side+top,..range(1,33).map(str))
  }))
  let main-header=context{
    set text(font:roman,size:10pt)
    let n=counter(page).get().first()
    pdf.artifact(if n==1{align(left,[Submitted to Quantitative Economics])}
      else if calc.even(n){grid(columns:(1fr,1fr),align:(left,right),str(n),[Submitted to Quantitative Economics])}
      else{grid(columns:(1fr,1fr),align:(left,right),[Submitted to Quantitative Economics],str(n))})
  }
  set page(paper:"us-letter",margin:(x:1.25in,top:113pt,bottom:1.25in),header-ascent:15pt,
    background:pdf.artifact([#numbers(right,66pt)#numbers(left,532pt)]),header:main-header)
  set text(font:roman,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12pt,all:false),justify:true,leading:6.7pt,spacing:6.7pt)
  let num(..n)={let v=n.pos().filter(i=>i>0);if v.len()==1{numbering("1.",..v)}else if v.len()<=3{numbering("1.1.1",..v)}else{none}}
  set heading(numbering:num)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(sticky:true,above:13pt,below:9pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):smallcaps
  show heading.where(level:2):set align(center)
  show heading.where(level:3):h=>[ #if h.numbering!=none{context counter(heading).display(h.numbering);[ ]}#emph(h.body) ]
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>emph([#h.body. ])
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show figure.caption.where(kind:table):c=>block(width:100%,sticky:true,align(center,[
    #if c.numbering!=none{smallcaps([Table #context c.counter.display(c.numbering).]);[ ]}
    #c.body
  ]))
  set table(inset:(x:3pt,y:3pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set footnote.entry(indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let table-body(body)=context{
    let owner=here()
    let c=counter("qe-table-note")
    c.update(0)
    {
      show footnote:f=>context{
        c.step()
        context{
          let mark=numbering("a",c.get().first())
          [#super(mark)#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<qe-table-note>]
        }
      }
      body
    }
    context{
      let notes=query(<qe-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in notes{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
      if notes.len()>0{counter(footnote).update(n=>n - notes.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<qe-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(5pt,weak:true)}
    table-body(p.body)
    if not p.above{v(5pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,below:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  show raw.where(block:true):oni-raw-block
  let sect(t,k)=if avail(k){heading(numbering:none,t);s(k);parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(x=>if has(x.at("name_en",default:"")){x.name_en}else{x.at("name",default:"")}).filter(has).dedup()
  let heading-front(t)=block(width:100%,sticky:true,below:13pt,align(center,t))
  let front(supp:false)={
    heading-front(if supp{[Supplement to “#title”]}else{title})
    if named{for a in authors{
      align(center,block(width:100%,above:8pt,below:5pt,{
        smallcaps(a.name)
        if units(a).len()>0{linebreak();text(size:10pt,style:"italic",units(a).join("; "))}
      }))
    }}
  }
  let author-note()={
    let em=authors.filter(a=>has(a.at("email",default:"")))
    if named and (em.len()>0 or ("author-notes","funding","acknowledgements","conflicts").any(avail)){
      footnote(numbering:n=>[],{
        for a in em{[#a.name: #link("mailto:"+a.email,a.email)];parbreak()}
        for k in ("author-notes","acknowledgements","funding","conflicts"){if avail(k){s(k);parbreak()}}
      })
      counter(footnote).update(0)
    }else if not named and avail("conflicts-blind"){
      footnote(numbering:n=>[],s("conflicts-blind"))
      counter(footnote).update(0)
    }
  }
  let abs()={
    if avail("abstract"){
      pad(x:36pt,block(width:100%,above:12pt,below:9pt,{
        set par(first-line-indent:0pt,justify:true,leading:7.7pt,spacing:7.7pt)
        set text(size:11pt)
        s("abstract")
      }))
    }
    if meta.keywords_list.len()>0{pad(x:36pt,block(width:100%,below:6pt,[#smallcaps[Keywords]. #meta.keywords_list.join(", ").]))}
    if has(g("jel_codes")){pad(x:36pt,block(width:100%,below:8pt,[#smallcaps[JEL classification]. #g("jel_codes").]))}
  }
  let appendix()=if avail("appendix"){
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:"A.1")
    show heading.where(level:1):h=>context block(width:100%,above:13pt,below:9pt,sticky:true,align(center,smallcaps([Appendix #counter(heading).display("A"): #h.body])))
    s("appendix")
  }
  let refs()=if avail("bibliography") or avail("bib_manual"){
    heading(numbering:none)[References]
    if avail("bibliography"){render-bib(s("bibliography"),size:12pt,leading:6.7pt,entry-spacing:6.7pt,hanging-indent:1em)}
    else{s("bib_manual")}
  }
  let main-body()={
    let b=s("body")
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[Materials and Methods],[Methodology],[Data and Methodology]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ai()=if avail(key){heading(level:if mi==none{1}else{2},numbering:none)[AI use declaration];s(key);parbreak()}
    let content={
      for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};x}
      if stop==none{ai()}
    }
    oni-run-in-headings(content,levels:(3,4,5))
  }
  let supplementary()={
    set page(paper:"us-letter",margin:1.25in,background:none,header:context pdf.artifact([
      #grid(columns:(1fr,1fr),align:(left,right),[Supplementary Material],str(counter(page).get().first()))
    ]))
    set par(first-line-indent:(amount:12pt,all:false),leading:2pt,spacing:6pt,justify:true)
    counter(heading).update(0)
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    front(supp:true)
    s("supplement")
    if mode!="complete"{sect("Supplementary material captions","supplementary-caption");refs()}
  }
  if mode=="supplement"{supplementary()}
  else{
    front()
    abs()
    author-note()
    main-body()
    s("tables");s("figures")
    sect("Additional captions","figure-legends")
    appendix()
    sect("Replication materials",if named{"replication"}else{"replication-blind"})
    sect("Data availability",if named{"data-availability"}else{"data-availability-blind"})
    sect("Supplementary material captions","supplementary-caption")
    refs()
    if avail("supplement"){
      if mode=="complete"{pagebreak(weak:true);supplementary()}
      else{block([Supplementary material is provided separately.])}
    }
  }
}

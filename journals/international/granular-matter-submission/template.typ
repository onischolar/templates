#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let val(k)=s(if named{k}else{k+"-blind"})
  let people=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let article-type=meta.at("article_type",default:"regular")
  let dbl=meta.at("layout",default:"iicol")=="iicol" and mode in ("main","complete")
  let inner=if dbl{66.9pt}else{25.4mm}
  let outer=if dbl{74.8pt}else{25.4mm}
  set document(title:meta.title,author:people.map(a=>a.name))
  set columns(gutter:8mm)
  set page(paper:"a4",columns:if dbl{2}else{1},margin:(inside:inner,outside:outer,top:26mm,bottom:if dbl{55mm}else{25.4mm}),numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:3.8pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:(..n)=>if n.pos().len()<=3{numbering("1.1",..n.pos())}else{""})
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set footnote(numbering:"1")
  set footnote(numbering:n=>{
    let count=query(selector(<granular-table-note>).before(here())).len()
    numbering("1",calc.max(1,n - count))
  })
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:4pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:9pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let table-content(body)=context{
    let start=here()
    counter("granular-table-note").update(0)
    {
      show footnote:f=>{
        counter("granular-table-note").step()
        context{let mark=numbering("a",counter("granular-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<granular-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<granular-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
    }
  }
  show footnote.entry:e=>context{if not query(<granular-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<source-note>).any(m=>m.value==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    let contents={
      if p.above{captions;v(5pt,weak:true)}
      p.body
      if not p.above{v(5pt,weak:true);captions}
      if p.note!=none{block(p.note)}
    }
    if p.kind==table{table-content(contents)}else{contents;p.footnotes}
  })
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let name(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let marked(a)=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
  let chosen=people.filter(a=>a.at("corresponding",default:false))
  let fallback=people.find(a=>has(a.at("email",default:"")))
  let corresponding(a)=a.at("corresponding",default:false) or (chosen.len()==0 and a==fallback)
  let front(show-abstract:true)={
    if mode in ("main","complete","title"){block(text(style:"italic",("regular":"Regular paper","brief":"Brief communication").at(article-type,default:"Regular paper")))}
    if has(meta.title){block(width:100%,below:10pt,text(size:17pt,weight:"bold",meta.title))}
    if named{
      if people.len()>0{
        block(width:100%,below:7pt,text(size:12pt,people.map(a=>[#name(a)#if has(marked(a)){super(marked(a))}#if corresponding(a){super("*")}]).join(", ")))
        for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
        for a in people{
          let details=("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
          if details.len()>0 or corresponding(a){block(width:100%,[#if corresponding(a){[Corresponding author: ]}#name(a)#if details.len()>0{[, #details.join("; ")] }])}
          if has(a.at("present_address",default:"")){block(width:100%,[#name(a) — #a.present_address])}
        }
      }
      if present("contact-details"){s("contact-details");parbreak()}
      if present("acknowledgements"){block(width:100%,above:7pt,[#strong[Acknowledgments.] #s("acknowledgements")])}
      if present("funding"){block(width:100%,above:7pt,[#strong[Funding.] #s("funding")])}
    }
    if not named and has(val("funding")){block(width:100%,above:7pt,[#strong[Funding.] #val("funding")])}
    if show-abstract{
      if present("abstract"){block(sticky:true,above:10pt,strong[Abstract]);s("abstract");parbreak()}
      if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join(" · ")])}
    }
    v(8pt,weak:true)
  }
  let title-notes()={
    if has(val("source-note")){footnote(numbering:n=>"")[#val("source-note")]}
    if named{
      if present("author-note"){footnote(numbering:n=>"")[#s("author-note")]}
      for a in people{if has(a.at("note",default:"")){footnote(numbering:n=>"")[#name(a): #a.note]}}
    }
  }
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let supplement()={
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    section([Supplementary material captions],"supplementary-caption")
    section([Supplementary material],"supplement")
  }
  let declarations(include-funding:false)={
    heading(numbering:none)[Statements and Declarations]
    let definitions=(( "competing-interests",[Competing interests]),("author-contributions",[Author contributions]),("ethics",[Ethics approval]),("consent",[Consent]),("data-availability",[Data availability]),("materials-availability",[Materials availability]),("code-availability",[Code availability]))
    if include-funding and has(val("funding")){heading(level:2,numbering:none)[Funding];val("funding");parbreak()}
    for (k,label) in definitions{
      if has(val(k)) or k=="competing-interests"{
        heading(level:2,numbering:none,label)
        if has(val(k)){val(k);parbreak()}
      }
    }
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:10pt,leading:3.8pt,entry-spacing:6pt,hanging-indent:12pt)}else{s("bib_manual")}
  }
  if mode=="title"{front(show-abstract:false);title-notes();return}
  if mode=="cover"{heading(numbering:none)[Cover letter];if has(meta.title){block(strong(meta.title))};if named{s("cover-letter")};return}
  if mode=="declarations"{declarations(include-funding:true);return}
  if mode=="graphical-abstract"{
    set page(width:8cm,height:auto,margin:0pt,numbering:none)
    show image:set image(width:100%)
    show figure:it=>it.body
    s("graphical-abstract")
    return
  }
  if mode=="supplement"{front(show-abstract:false);block([Granular Matter]);supplement();refs();return}
  if dbl{
    context{
      if measure(front(),width:160mm).height>130mm{
        set page(columns:1)
        front();title-notes();pagebreak(weak:true)
      }else{
        place(top+left,scope:"parent",float:true,clearance:8pt,block(width:100%,front()))
        title-notes()
      }
    }
  }else{front();title-notes()}
  counter(footnote).update(0)
  let body=s("body")
  let nodes=if has(body){body.at("children",default:(body,))}else{()}
  let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
  let ai()=if has(val("ai-declaration")){heading(level:2,numbering:none)[AI use disclosure];val("ai-declaration");parbreak()}
  if method!=none{
    let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1)
    let stop=if next==none{nodes.len()}else{method+1+next}
    nodes.slice(0,stop).join();ai();nodes.slice(stop).join()
  }else{nodes.join();ai()}
  s("figures");s("tables")
  if present("appendix"){
    let doc=s("appendix")
    let pieces=doc.at("children",default:(doc,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else if n.pos().len()<=3{letter+"."+n.pos().slice(1).map(str).join(".")}else{""})
        show heading.where(level:1):h=>block(width:100%,above:11pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
      }
    }
  }
  section([Additional notes],"notes")
  if has(s("body")) or has(s("abstract")) or has(val("competing-interests")){declarations()}
  refs()
  if mode=="complete"{
    if present("graphical-abstract"){pagebreak(weak:true);section([Graphical abstract],"graphical-abstract")}
    if named and present("cover-letter"){pagebreak(weak:true);section([Cover letter],"cover-letter")}
    if present("supplement") or present("supplementary-caption"){pagebreak(weak:true);supplement()}
  }else{
    if named and present("cover-letter"){block([The cover letter is submitted separately.])}
    if present("graphical-abstract"){block([The graphical abstract accompanies the manuscript as a separate item.])}
    if present("supplement") or present("supplementary-caption"){block([Supplementary material is supplied separately.])}
  }
}

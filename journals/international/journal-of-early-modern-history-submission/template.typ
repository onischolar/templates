#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:2em))
  show:oni-figures
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let main-layout=mode=="main"
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:.5in)
  set block(spacing:lead)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set par(justify:false,first-line-indent:0pt)
  show heading.where(level:1):set block(above:lead,below:lead,sticky:true)
  show heading.where(level:3):set par(justify:false,first-line-indent:0pt)
  show heading.where(level:4):set par(justify:false,first-line-indent:0pt)
  show heading.where(level:5):set par(justify:false,first-line-indent:0pt)
  show heading.where(level:6):set par(justify:false,first-line-indent:0pt)
  show heading.where(level:4):set block(above:lead,below:lead,sticky:true)
  show heading.where(level:5):set block(above:lead,below:lead,sticky:true)
  show heading.where(level:6):set block(above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:2):it=>context{
    if it.numbering==none{text(weight:"bold",style:"italic")[#it.body #h(.5em)]}
    else{text(weight:"bold",style:"italic")[#numbering(it.numbering,..counter(heading).at(it.location())) #it.body #h(.5em)]}
  }
  show heading.where(level:2,numbering:none):it=>text(weight:"bold",style:"italic")[#it.body #h(.5em)]
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set block(above:lead,below:lead,sticky:true)
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(kind:image):c=>context align(left,[Figure #c.counter.display(c.numbering). #c.body])
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:lead)
  show figure.caption:set align(left)
  show table.cell:set par(leading:lead,first-line-indent:0pt,spacing:lead)
  set table(inset:(x:5pt,y:4pt))
  let notes-counter=counter("jemh-endnotes")
  show footnote:f=>context{
    notes-counter.step()
    context{let n=notes-counter.get().first();[#super(str(n))#metadata((n:n,body:f.body))<jemh-note>]}
  }
  set footnote.entry(separator:none)
  show footnote.entry:none
  let endnotes(user:true)=context{
    let entries=query(<jemh-note>).map(v=>v.value)
    if entries.len()>0 or (user and has(s("endnotes"))){
      heading(numbering:none)[Endnotes]
      set par(first-line-indent:0pt)
      for e in entries{block(width:100%,[#str(e.n). #e.body])}
      if user{s("endnotes")}
    }
  }
  let sec(k,l,numbered:false)=if has(s(k)){if numbered{heading(level:1,l)}else{heading(level:1,numbering:none,outlined:false,l)};s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,align(left,{set par(justify:false);text(size:14pt,weight:"bold",meta.title)}))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let institutions=people.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(institutions.position(x=>x==u)+1)).join(",")
  let identity()=if named{
    if people.len()>0{
      block(width:100%,align(center,people.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join(", ",last:" and ")))
      for (i,u) in institutions.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
      for a in people{
        if has(a.at("address",default:"")) and a.address not in units(a){block([#a.name: #a.address])}
        if has(a.at("present_address",default:"")){block([Present address (#a.name): #a.present_address])}
        if a.at("corresponding",default:false){block([#text("*")Correspondence: #a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}])}
        if not a.at("corresponding",default:false) and has(a.at("email",default:"")){block([#a.name: #a.email])}
        if has(a.at("orcid",default:"")){let url=if a.orcid.starts-with("https://"){a.orcid}else{"https://orcid.org/"+a.orcid};block([#a.name: #link(url)])}
        if has(a.at("note",default:"")){block([#a.name: #a.note])}
      }
    }
    if has(g("correspondence")){block(g("correspondence"))}
    sec("author-note",[Author notes])
  }
  let front()={title();identity()}
  let refs-section()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[Reference checking list]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let art-source(content,main:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<jemh-fig>])
        if main{align(left,block(width:100%,[#if n!=none{[Fig. #n here. ]}#if p.title!=none{p.title} Original illustration supplied separately. #if p.translated!=none{p.translated} #if p.note!=none{p.note} #p.footnotes]))}
      }
    }
    show image:i=>{pdf.artifact([#metadata((n:none,body:i,title:none,note:none,translated:none,footnotes:[]))<jemh-fig>]);if main{align(left,block(width:100%,[Original illustration supplied separately.]))}}
    if main{content}else{
      show heading:set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show figure.where(kind:table):f=>pdf.artifact([])
      show table:t=>pdf.artifact([])
      show footnote:f=>pdf.artifact([])
      content
    }
  }
  let captured(legends:false)=context{
    for (i,x) in query(<jemh-fig>).map(m=>m.value).enumerate(){
      if legends{
        if x.n!=none or x.title!=none{block(width:100%,[#if x.n!=none{[Figure #x.n. ]}#if x.title!=none{x.title}])}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        x.footnotes
      }else{
        if i>0{pagebreak(weak:true)}
        align(center,x.body)
        if x.n!=none or x.title!=none{block([#if x.n!=none{[Figure #x.n. ]}#if x.title!=none{x.title}])}
        if x.note!=none{block(x.note)}
      }
    }
  }
  let table-source(content,main:false)={
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<jemh-table>])
        if main{block([#if n!=none{[Table #n. ]}#if p.title!=none{p.title} Table supplied separately.])}
      }
    }
    show table:x=>pdf.artifact([#metadata((n:none,body:x,title:none,note:none,translated:none,footnotes:[]))<jemh-table>#if main{block([Unnumbered table supplied separately.])}])
    if main{content}else{
      show heading:set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show figure.where(kind:image):f=>pdf.artifact([])
      show image:i=>pdf.artifact([])
      show footnote:f=>pdf.artifact([])
      content
    }
  }
  let captured-tables()=context{
    for (i,x) in query(<jemh-table>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      if x.n!=none or x.title!=none{block(width:100%,sticky:true,[#if x.n!=none{[Table #x.n. ]}#if x.title!=none{x.title}])}
      x.body
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let summary()={
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let body()={
    let c=s("body")
    if has(c){
      let parts=c.at("children",default:(c,)).filter(x=>x.func()!=parbreak and x not in ([],[ ]))
      if parts.len()>0 and parts.first().func()!=heading{heading[Introduction]}
      oni-run-in-headings(c,levels:(2,))
    }
    s("tables");s("figures")
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);context block(width:100%,sticky:true,strong([Appendix #counter(heading).display("A"). #h.body]))}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    oni-run-in-headings(c,levels:(2,))
  }
  let supplemental()={title();identity();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);set figure(numbering:"S1");sec("supplementary",[Supplementary material]);sec("supplementary-captions",[Supplementary captions])}
  let statement(k,lab)=sec(if named{k}else{k+"-blind"},lab)
  if mode=="references"{refs-section();return}
  if mode=="cover"{if named{front();sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Reviewer suggestions])};return}
  if mode=="title"{front();summary();if named{sec("acknowledgements",[Acknowledgements])};return}
  if mode=="supplement"{supplemental();endnotes(user:false);return}
  if mode in ("figures","captions","tables"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    if mode=="tables"{table-source(summary());table-source(body());table-source(appendix());counter(footnote).update(0);captured-tables();endnotes(user:false);return}
    art-source(summary());art-source(body());art-source(appendix())
    if mode=="captions"{heading(numbering:none)[Figure captions]}
    captured(legends:mode=="captions")
    if mode=="captions"{s("figure-legends")}
    endnotes(user:false)
    return
  }
  front()
  let main-content(c)=if main-layout{art-source(c,main:true)}else{c}
  main-content(summary())
  counter(heading).update(0)
  main-content(body())
  if named{if main-layout and has(s("acknowledgements")){block([Acknowledgements are supplied on the separate title page.])}else{sec("acknowledgements",[Acknowledgements])};sec("author-contributions",[Author contributions])}
  statement("ethics",[Ethics]);statement("competing-interests",[Conflict of Interest]);statement("funding",[Funding]);statement("data-availability",[Data availability]);statement("ai-declaration",[AI disclosure])
  if has(s("notes")){block([Additional note#footnote(s("notes"))])}
  main-content(appendix())
  if main-layout{
    sec("figure-legends",[Additional figure captions])
    if has(s("supplementary")) or has(s("supplementary-captions")){block([Supplementary material is supplied separately.])}
    if named and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){block([The cover letter and reviewer information are supplied separately.])}
    endnotes()
    if has(s("bib_manual")){
      heading(numbering:none)[Manually entered references];s("bib_manual")
    }
  }else{
    sec("figure-legends",[Figure captions])
    if has(s("supplementary")) or has(s("supplementary-captions")){pagebreak(weak:true);supplemental()}
    if named{sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Reviewer suggestions])}
    endnotes()
    refs-section()
  }
}

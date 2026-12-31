#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:2em))
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let main-layout=mode=="main"
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let lead=15.6pt
  let fl="Figure"
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"GB")
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:.5in)
  set block(spacing:6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[#fl])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(kind:image):c=>context align(left,[ #fl #c.counter.display(c.numbering). #c.body])
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:lead)
  show table.cell:set par(leading:lead,first-line-indent:0pt,spacing:lead)
  set table(inset:(x:5pt,y:4pt))
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,first-line-indent:0pt)
  let sec(k,l,numbered:false)=if has(s(k)){if numbered{heading(level:1,l)}else{heading(level:1,numbering:none,outlined:false,l)};s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,align(left,{set par(justify:false);text(size:12pt,weight:"bold",meta.title)}))}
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
        for (l,k) in (("Department","department"),("Location","location"),("Telephone","phone")){if has(a.at(k,default:"")){block([#a.name — #l: #a.at(k)])}}
      }
    }
    if has(g("correspondence")){block(g("correspondence"))}
    if has(g("telephone")){block([Telephone: #g("telephone")])}
    if has(g("fax")){block([Fax: #g("fax")])}
    sec("contact-details",[Correspondence]);sec("present-address",[Present address details])
    sec("author-current-position",[Current positions]);sec("author-biographies",[Author biographies])
    sec("author-note",[Author notes])
  }
  let front()={title();identity()}
  let refs-section()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let art-layout(p)={
    let captions={p.words;p.captions}
    let cg=if p.caption!=none or p.translated!=none{v(6pt,weak:false)}else{[]}
    if p.above{captions;cg;p.body}else{p.body;cg;captions}
    if p.note!=none{block(above:0.35em,align(left,p.note))}
    p.footnotes
  }
  show:oni-figures.with(layout:art-layout)
  let art-source(content,main:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<ioa-fig>])
        if main{block(width:100%,[#if n!=none{[[Insert #fl #n here.]]}else{[[Insert illustration here.]]}])}
      }
    }
    show image:i=>{pdf.artifact([#metadata((n:none,body:i,title:none,note:none,translated:none,footnotes:[]))<ioa-fig>]);if main{block([[Insert illustration here.]])}}
    if main{content}else{
      show heading:set heading(outlined:false,bookmarked:false)
      set math.equation(alt:"Equation")
      show math.equation:e=>pdf.artifact([])
      show selector(text).or(heading).or(ref).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show figure.where(kind:table):f=>pdf.artifact([])
      show table:t=>pdf.artifact([])
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ioa-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context{if not query(<ioa-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let captured(legends:false)=context{
    for (i,x) in query(<ioa-fig>).map(m=>m.value).enumerate(){
      if legends{
        if x.n!=none or x.title!=none{block(width:100%,[#if x.n!=none{[ #fl #x.n. ]}#if x.title!=none{x.title}])}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        x.footnotes
      }else{
        if i>0{pagebreak(weak:true)}
        align(center,x.body)
        if x.n!=none or x.title!=none{block(inset:(top:6pt),[#if x.n!=none{[ #fl #x.n. ]}#if x.title!=none{x.title}])}
        if x.note!=none{block(x.note)}
        if x.translated!=none{block(x.translated)}
        x.footnotes
      }
    }
  }
  let table-source(content,main:false)={
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<ioa-table>])
        if main{block([#if n!=none{[[Insert Table #n here.]]}else{[[Insert table here.]]}])}
      }
    }
    show table:x=>{pdf.artifact([#metadata((n:none,body:x,title:none,note:none,translated:none,footnotes:[]))<ioa-table>]);if main{block([[Insert unnumbered table here.]])}}
    if main{content}else{
      show heading:set heading(outlined:false,bookmarked:false)
      set math.equation(alt:"Equation")
      show math.equation:e=>pdf.artifact([])
      show selector(text).or(heading).or(ref).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show figure.where(kind:image):f=>pdf.artifact([])
      show image:i=>pdf.artifact([])
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ioa-hidden-note>])}
      content
    }
  }
  let captured-tables(legends:false)=context{
    for (i,x) in query(<ioa-table>).map(m=>m.value).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if x.n!=none or x.title!=none{block(width:100%,sticky:true,inset:(bottom:6pt),[#if x.n!=none{[Table #x.n. ]}#if x.title!=none{x.title}])}
      if not legends{x.body}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let summary()={
    sec("abstract",[ABSTRACT])
    let trial=if named{g("trial_registration")}else{s("trial-registration-blind")}
    if has(trial){block([*Trial registration:* #trial])}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let body()={s("body");s("tables");s("figures")}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);context block(width:100%,sticky:true,strong([Appendix #counter(heading).display("A"). #h.body]))}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    c
  }
  let supplemental()={title();identity();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);set figure(numbering:"S1");sec("supplementary",[Supplementary material]);sec("supplementary-captions",[Supplementary captions])}
  let declarations()=if named{
    sec("acknowledgements",[Acknowledgments]);sec("author-contributions",[Author contributions])
    heading(numbering:none)[Statements and Declarations]
    for (k,l) in (("ethics","Ethical considerations"),("consent-participate","Consent to participate"),("consent-publication","Consent for publication"),("competing-interests","Declaration of conflicting interest"),("funding","Funding statement"),("data-availability","Data availability")){
      heading(level:2,numbering:none,l);s(k);parbreak()
    }
    sec("ai-declaration",[AI use disclosure])
  }
  let nc=counter("ioa-endnotes")
  show footnote.entry:f=>context{if not query(<ioa-note>).any(x=>x.value.origin==f.note.location()){f}}
  let endnotes()=context{
    let ns=query(<ioa-note>).map(x=>x.value)
    if ns.len()>0 or has(s("notes")){heading(numbering:none)[Notes];for n in ns{block(width:100%,[#metadata(none)#label("ioa-note-"+str(n.n))#super(str(n.n)) #n.body])};s("notes")}
  }
  let note-flow(body)={
    show footnote:f=>context{nc.step();context{let n=nc.get().first();[#metadata((n:n,body:f.body,origin:f.location()))<ioa-note>#link(label("ioa-note-"+str(n)),super(str(n)))]}}
    body
  }
  if mode=="cover"{if named{front();sec("cover-letter",[Cover letter])}else{title();block([Identifying correspondence is omitted from the anonymous copy.])};return}
  if mode=="title"{front();if named{declarations()};return}
  if mode=="supplement"{supplemental();return}
  if mode in ("figures","captions","tables"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    if mode=="tables"{table-source(summary());table-source(body());table-source(appendix());counter(footnote).update(0);captured-tables();return}
    art-source(summary());art-source(body());art-source(appendix())
    if mode=="captions"{heading(numbering:none)[Illustration captions]}
    captured(legends:mode=="captions")
    if mode=="captions"{s("figure-legends");counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(heading).update(0);table-source(summary());table-source(body());table-source(appendix());heading(numbering:none)[Table captions];captured-tables(legends:true);s("table-legends")}
    return
  }
  front()
  if named{declarations();pagebreak(weak:true);title()}
  summary()
  let main-content(c)=if main-layout{art-source(table-source(c,main:true),main:true)}else{c}
  counter(heading).update(0)
  note-flow(main-content(body()))
  note-flow(main-content(appendix()))
  if not named{
    sec("ethics-blind",[Ethical considerations]);sec("competing-interests-blind",[Declaration of conflicting interest])
    sec("funding-blind",[Funding statement]);sec("data-availability-blind",[Data availability]);sec("ai-declaration-blind",[AI use disclosure])
  }
  endnotes()
  refs-section()
  if main-layout{
    if has(s("figure-legends")){block([Additional figure captions are supplied separately.])}
    if has(s("table-legends")){block([Additional table captions are supplied separately.])}
    if has(s("supplementary")) or has(s("supplementary-captions")){block([Supplementary material is supplied separately.])}
    if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
  }else{
    sec("figure-legends",[Figure captions]);sec("table-legends",[Table captions])
    if has(s("supplementary")) or has(s("supplementary-captions")){pagebreak(weak:true);supplemental()}
    if named{sec("cover-letter",[Cover letter])}
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:2em))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let filled(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let et=meta.lang_code.starts-with("et")
  let tr(en,ee)=if et{ee}else{en}
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let fl=tr("Figure","Joonis")
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=3pt
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:fl)
  show figure.where(kind:table):set figure(supplement:tr("Table","Tabel"))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(kind:image):c=>context align(left,[ #c.supplement #c.counter.display(c.numbering). #c.body])
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:lead)
  show table.cell:set par(leading:lead,first-line-indent:0pt,spacing:lead)
  set table(inset:(x:5pt,y:4pt))
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  show image.where(alt:none):set image(alt:tr("Description not supplied.","Kirjeldus puudub."))
  set math.equation(numbering:"(1)")
  let sec(k,l)=if filled(k){heading(numbering:none,outlined:false,l);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,align(left,text(size:14pt,weight:"bold",meta.title)))}
  let identity()=if named{
    for a in people{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (k,l) in (("address",tr("Address","Aadress")),("email",tr("Email","E-post")),("phone",tr("Telephone","Telefon")),("orcid","ORCID"),("present_address",tr("Present address","Praegune aadress")),("note",tr("Author note","Autori märkus"))){
        let v=a.at(k,default:"")
        if has(v){block([#l: #v])}
      }
      if a.at("corresponding",default:false){block(tr("Corresponding author","Vastutav autor"))}
    }
    sec("author-note",tr("Author notes","Autori märkused"))
  }
  let front()={title();identity();if has(g("short_title")){block([#tr("Running title","Lühipealkiri"): #g("short_title")])}}
  let refs()=if filled("bibliography") or filled("bib_manual"){
    heading(numbering:none,tr("Manually entered references","Käsitsi lisatud viited"))
    if filled("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let abstract()={sec("abstract",tr("Abstract","Annotatsioon"));if meta.keywords_list.len()>0{block([#tr("Keywords","Märksõnad"): #meta.keywords_list.join(", ")])}}
  let body()={s("body");s("tables");s("figures")}
  let long-summary()={
    let ls=(s("summary"),s("summary-en"),s("summary-et")).filter(has).dedup()
    if ls.len()>0 or has(g("summary_title")){
      heading(numbering:none,tr("Resümee","Summary"))
      if has(g("summary_title")){block(strong(g("summary_title")))}
      if filled("summary"){text(lang:if et{"en"}else{"et"},s("summary"));parbreak()}
      if filled("summary-en") and s("summary-en")!=s("summary"){text(lang:"en",s("summary-en"));parbreak()}
      if filled("summary-et") and s("summary-et") not in (s("summary"),s("summary-en")){text(lang:"et",s("summary-et"))}
    }
  }
  let declarations()={
    for (k,l) in (("ethics",tr("Ethical considerations","Eetilised kaalutlused")),("competing-interests",tr("Conflicts of interest","Huvide konflikt")),("ai-declaration",tr("AI disclosure","Tehisintellekti kasutamine"))){sec(if named{k}else{k+"-blind"},l)}
    if named{sec("author-contributions",tr("Author contributions","Autorite panus"))}
    sec(if named{"data-availability"}else{"data-availability-blind"},tr("Data Availability Statement","Andmete kättesaadavuse avaldus"))
    if named and (filled("acknowledgements") or filled("funding")){
      heading(numbering:none,tr("Acknowledgements","Tänuavaldus"))
      s("acknowledgements");if filled("funding"){block(s("funding"))}
    }
  }
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  let image-alts(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alts).flatten()+image-alts(c.at("body",default:none))}
  let alt-line(b,t)={
    let vals=image-alts(b).filter(x=>x not in (none,"") and x!=plain(t)).dedup()
    if vals.len()>0{block(width:100%,[*#tr("Alt text","Alternatiivtekst"):* #vals.join("; ")])}
  }
  let art-layout(p)={
    show image:i=>i
    oni-figure-layout(p)
  }
  show:oni-figures.with(layout:art-layout)
  let art-source(content,main:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<acta-fig>])
        if main{block(width:100%,if n!=none{[#tr("Insert here Figure no.","Siia lisada joonis nr") #n]}else{[#tr("Insert illustration here.","Siia lisada illustratsioon.")]} )}
      }
    }
    show image:i=>{pdf.artifact([#metadata((n:none,body:i,title:none,note:none,translated:none,footnotes:[]))<acta-fig>]);if main{block([#tr("Insert illustration here.","Siia lisada illustratsioon.")])}}
    if main{content}else{
      show heading:set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show figure.where(kind:table):f=>pdf.artifact([])
      show table:t=>pdf.artifact([])
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<acta-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context{if not query(<acta-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let captured(legends:false)=context{
    for (i,x) in query(<acta-fig>).map(m=>m.value).enumerate(){
      if legends{
        if x.n!=none or x.title!=none{block(width:100%,[#if x.n!=none{[ #fl #x.n. ]}#if x.title!=none{x.title}])}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        x.footnotes
        alt-line(x.body,x.title)
      }else{
        if i>0{pagebreak(weak:true)}
        align(center,x.body)
        if x.n!=none or x.title!=none{block([#if x.n!=none{[ #fl #x.n. ]}#if x.title!=none{x.title}])}
        if x.note!=none{block(x.note)}
      }
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:tr("Appendix","Lisa"))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);context block(width:100%,sticky:true,strong([#tr("Appendix","Lisa") #counter(heading).display("A"). #h.body]))}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[#tr("Appendix","Lisa")]}
    c
  }
  let supplementary-content()=if filled("supplementary"){
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    s("supplementary")
  }
  if mode=="title"{front();return}
  if mode=="cover"{
    if named{
      front()
      sec("cover-letter",tr("Covering letter","Kaaskiri"))
      sec("submission-confirmation",tr("Originality and exclusive submission","Originaalsus ja avaldamiskinnitus"))
      sec("author-approval",tr("Author approval","Autorite nõusolek"))
      sec("competing-interests",tr("Conflicts of interest","Huvide konflikt"))
      sec("preprint-disclosure",tr("Preprint disclosure","Eeltrüki teave"))
    }
    return
  }
  if mode in ("figures","captions"){
    set page(numbering:none)
    if named{title();block(people.map(a=>a.name).join(", "))}
    art-source(abstract());art-source(body());art-source(appendix());art-source(supplementary-content());art-source(long-summary())
    if mode=="captions"{heading(numbering:none,tr("Illustration captions","Illustratsioonide pealkirjad"))}
    captured(legends:mode=="captions")
    if mode=="captions"{s("figure-legends")}
    return
  }
  front()
  let content(c)=if mode=="text"{art-source(c,main:true)}else{c}
  content(abstract())
  content(body())
  if filled("notes"){block([#tr("Additional note","Lisamärkus")#footnote(s("notes"))])}
  content(appendix())
  sec("figure-legends",tr("Additional illustration captions","Illustratsioonide lisapealkirjad"))
  sec("table-legends",tr("Additional table notes","Tabelite lisamärkused"))
  if filled("supplementary"){heading(numbering:none,tr("Supplementary material","Lisamaterjal"));content(supplementary-content())}
  refs()
  if named and (filled("cover-letter") or filled("submission-confirmation") or filled("author-approval") or filled("preprint-disclosure")){block([#tr("The covering letter and submission confirmations accompany the manuscript separately.","Kaaskiri ja esitamise kinnitused lisatakse käsikirjale eraldi.")])}
  declarations()
  content(long-summary())
}

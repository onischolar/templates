#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let code=m("lang_code",d:"en")
  let es=code=="es"
  let tr(a,b,c:none,d:none)=if code=="es"{a}else if code=="pt" and c!=none{c}else if code=="fr" and d!=none{d}else{b}
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let mode=m("document_mode",d:"main")
  set document(title:meta.title,author:people.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-sans,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:code)
  set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:20pt,below:1.8pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],c:[Figura],d:[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],c:[Tabela],d:[Tableau]))
  show: oni-figures
  let field(label,c)=if has(c){heading(numbering:none,label);c;parbreak()}
  let safe(k)=if blind{s(k+"-blind")}else{s(k)}
  let title-for(k)=if k==code{m("title")}else if k=="es"{m("title_es")}else if k=="en"{m("title_en")}else{""}
  let abs-for(k)=if k==code{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
  let keys-for(k)=if k==code{meta.keywords_list.join("; ")}else if k=="es"{m("keywords_es")}else if k=="en"{meta.keywords_en_list.join("; ")}else{""}
  let titles()={
    set par(first-line-indent:0pt)
    for k in (code,"es","en").dedup(){
      let t=title-for(k)
      if has(t){block(width:100%,sticky:true,above:6pt,below:12pt,align(left,strong(t)))}
    }
  }
  let identities()=if not blind{
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%,strong(a.name))
      for u in a.at("affiliation_list",default:()){if has(u.name){block(width:100%,u.name)}}
      if has(a.at("email",default:"")){block(width:100%,a.email)}
      if has(a.at("orcid",default:"")){block(width:100%,a.orcid)}
    }
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    for k in (code,"es","en").dedup(){
      let label=if k=="es"{[Resumen]}else if k=="pt"{[Resumo]}else if k=="fr"{[Résumé]}else{[Abstract]}
      let key-label=if k=="es"{[Palabras clave:]}else if k=="pt"{[Palavras-chave:]}else if k=="fr"{[Mots-clés :]}else{[Keywords:]}
      field(label,abs-for(k))
      if has(keys-for(k)){block(width:100%)[#strong(key-label) #keys-for(k)]}
    }
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading(numbering:none,tr([Referencias],[References]))
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0.5in,leading:1.8pt,entry-spacing:1.8pt)
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[#tr([Anexo],[Appendix],c:[Apêndice],d:[Annexe]) #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:tr([Anexo],[Appendix],c:[Apêndice],d:[Annexe]))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    s("appendix")
  }

  let contact()=if not blind{
    if has(m("affiliation_es")){block(width:100%)[#strong([Afiliaciones en español:]) #m("affiliation_es")]}
    if has(m("postal_address")){block(width:100%)[#strong([Postal address:]) #m("postal_address")]}
    if has(m("phone")){block(width:100%)[#strong([Telephone:]) #m("phone")]}
    if has(m("corresponding_author")){block(width:100%)[#strong([Corresponding author:]) #m("corresponding_author")]}
  }
  let sign()={v(24pt);block(width:48%,line(length:100%,stroke:0.7pt));block(width:100%)[Name and signature]}
  if mode=="declarations"{
    titles()
    if not blind{
      identities()
      contact()
      field([Originality and exclusivity],s("originality-statement"))
      if has(s("originality-statement")){sign()}
      field([Declaration of interest],s("conflict-of-interest"))
      if has(s("conflict-of-interest")){sign()}
      field([Author contributions (CRediT)],s("author-contributions"))
      if has(s("author-contributions")){sign()}
    }
    if blind{field([Declaration of interest],s("conflict-of-interest-blind"))}
  }else{
    titles()
    identities()
    contact()
    abstracts()
    if has(s("body")) and (has(abs-for("en")) or has(abs-for("es"))){pagebreak(weak:true)}
    counter(heading).update(0)
    s("body")
    s("figures")
    s("tables")
    if not blind{
      field([Funding],s("funding"))
      field([Acknowledgements],s("acknowledgements"))
    }
    field([AI disclosure],safe("ai-disclosure"))
    if not blind and (has(s("originality-statement")) or has(s("conflict-of-interest")) or has(s("author-contributions"))){
      block(width:100%)[Originality, conflicts of interest and CRediT declarations are available in the Signed declarations export.]
    }
    refs()
    appendix()
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let pv(k)=if named{g(k)}else{""}
  let tr=meta.lang_code=="tr"
  let l(t,e)=if tr{t}else{e}
  let c(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let mode=g("export_mode",d:"initial")
  let accepted=mode=="accepted"
  let typ=g("article_type",d:"research")
  let blue=rgb("#0D6096")
  let serif=("Cambria",)+latin-serif
  let sans=("Calibri",)+latin-sans
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:if accepted{(x:15mm,top:15mm,bottom:20mm)}else{30mm},numbering:"1",footer:context align(right,counter(page).display("1")))
  set text(font:serif,size:if accepted{9pt}else{10pt},top-edge:if accepted{9pt}else{10pt},bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:if accepted{1.35pt}else{1.5pt},spacing:6pt,justify:true)
  let identities()=if named and authors.len()>0{
    block(width:100%,above:4pt,below:6pt,{
      set par(first-line-indent:0pt,justify:false,spacing:3pt)
      text(font:sans,size:12pt,top-edge:12pt,authors.enumerate().map(((i,a))=>[#a.name#super(str(i+1))]).join(", "))
      for (i,a) in authors.enumerate(){
        if units(a).len()>0 or has(a.at("email",default:"")) or has(a.at("orcid",default:"")){parbreak();[#super(str(i+1)) #units(a).join("; ") #if has(a.at("email",default:"")){[(#a.email)]} #if has(a.at("orcid",default:"")){[ORCID: #a.orcid]}]}
      }
    })
  }
  if mode=="title-page"{
    set page(margin:(x:15mm,top:15mm,bottom:16mm),numbering:none,footer:none)
    set text(font:sans,size:10pt,top-edge:10pt)
    set par(leading:1.5pt,spacing:6pt,justify:false)
    grid(columns:(15mm,1fr),align:left+horizon,image("journal-mark.png",width:12mm,alt:"PAJES journal emblem"),strong[PAMUKKALE UNIVERSITY JOURNAL OF ENGINEERING SCIENCES])
    line(length:100%,stroke:.5pt)
    align(center,strong[COVER PAGE])
    align(right,[Research Article #if typ=="research"{[☒]}else{[☐]} \ Review Article #if typ=="review"{[☒]}else{[☐]}])
    strong[Article Title:];parbreak();meta.title
    for (yes,tt) in ((g("exclusive_submission")=="yes",[This article has been submitted exclusively to the Pamukkale University Journal of Engineering Sciences and has not been submitted to any other journal.]),(g("submission_history")=="new",[This article has not previously been submitted to the journal.]),(g("submission_history")=="resubmission",[This article has previously been submitted to the journal, and the revised version is being submitted.])){parbreak();grid(columns:(12pt,1fr),align:left+top,if yes{[☒]}else{[☐]},tt)}
    if named{
      parbreak();strong[Author Information];parbreak()
      for (i,a) in authors.enumerate(){grid(columns:(32mm,1fr),align:left+top,stroke:.4pt,inset:4pt,a.name,[#units(a).join("; ") #if has(a.at("orcid",default:"")){[ORCID: #a.orcid]} #if has(a.at("email",default:"")){[e-mail: #a.email]}]);parbreak()}
      if has(pv("corresponding_phone")){[#pv("corresponding_phone")]}
    }
    return
  }
  if accepted{
    grid(columns:(18mm,1fr,21mm),column-gutter:3mm,align:center+horizon,image("journal-mark.png",width:12mm,alt:"PAJES journal emblem"),align(center,{text(font:sans,weight:"bold",size:14pt,top-edge:14pt,[Pamukkale University Journal of Engineering Sciences]);if has(pv("publication_info")){parbreak();pv("publication_info")}}),image("journal-cover.png",width:19mm,alt:"PAJES journal cover"))
    line(length:100%,stroke:.5pt)
  }
  block(width:100%,sticky:true,below:6pt,{set par(first-line-indent:0pt,justify:false);text(font:sans,size:if accepted{16pt}else{14pt},top-edge:if accepted{16pt}else{14pt},weight:"bold",fill:if accepted{blue}else{black},meta.title)})
  if has(g("title_other")){block(width:100%,below:6pt,text(font:sans,weight:"bold",size:if accepted{12pt}else{11pt},top-edge:if accepted{12pt}else{11pt},g("title_other")))}
  if accepted{identities()}
  let main=s("abstract")
  let abstract=c(main,if tr{s("abstract-tr")}else{s("abstract-en")})
  let translated=if tr{s("abstract-en")}else{s("abstract-tr")}
  let structured()={
    if has(abstract){abstract;parbreak()}
    for (k,t) in (("abstract-context",l([Bağlam],[Context])),("abstract-objective",l([Amaç],[Objective])),("abstract-method",l([Yöntem],[Method])),("abstract-results",l([Bulgular],[Results])),("abstract-conclusion",l([Sonuç],[Conclusion]))){
      if has(s(k)){text(weight:"bold",style:"italic",fill:if accepted{blue}else{black},t);[—];s(k);parbreak()}
    }
    if has(meta.keywords_list.join(", ")){parbreak();strong(l([Anahtar Kelimeler—],[Key Words—]));meta.keywords_list.join(", ")}
    if has(translated){parbreak();strong(l([Abstract],[Özet]));parbreak();translated;if has(g("keywords_other")){parbreak();strong(l([Key Words—],[Anahtar Kelimeler—]));g("keywords_other")}}
    if has(s("graphical-abstract")){parbreak();show figure:set figure(numbering:none);s("graphical-abstract")}
  }
  if accepted{
    block(width:100%,above:6pt,below:8pt,{
      set text(font:sans,size:9pt,top-edge:9pt)
      set par(leading:1.35pt,spacing:4pt,first-line-indent:0pt,justify:true)
      grid(columns:(43mm,4mm,1fr),align:left+top,
        {text(fill:blue,weight:"bold",[A R T I C L E   I N F O]);parbreak();line(length:100%,stroke:.5pt)
          for (k,t) in (("received",[Received:]),("accepted",[Accepted:]),("article_doi",[DOI:])){if has(pv(k)){[#t #pv(k)];parbreak()}}
          if named{let es=authors.filter(a=>a.at("corresponding",default:false));for a in es{[Corresponding author: #a.name #a.at("email",default:"")];parbreak()}}},
        [],{text(fill:blue,weight:"bold",[A B S T R A C T]);parbreak();line(length:100%,stroke:.5pt);structured()})
    })
    if has(s("body")) or has(s("bibliography")) or has(s("appendix")){pagebreak(weak:true)}
  }else{
    // A named preview remains readable; submission anonymity is independently selected.
    identities()
    align(center,text(font:sans,weight:"bold",l([Özet],[Abstract])))
    {set text(font:sans,size:10pt,top-edge:10pt);set par(leading:1.5pt,spacing:4pt);structured()}
    if has(s("body")){pagebreak(weak:true)}
  }
  set page(columns:2) if accepted
  let hnum(..n)={
    let v=n.pos()
    if v.len()==1{numbering("I.",v.first())}else if v.len()==2{numbering("A.",v.at(1))}else{numbering("1.",v.last())}
  }
  set heading(numbering:hnum)
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading:it=>context block(width:100%,sticky:true,above:8pt,below:3pt,{
    set text(font:sans,weight:if it.level>=4{"regular"}else{"bold"},style:if it.level>=4{"italic"}else{"normal"},fill:if accepted{blue}else{black})
    set par(first-line-indent:0pt,justify:false)
    if it.numbering!=none{counter(heading).display(it.numbering);[ ]}
    if it.level==1{upper(it.body)}else{it.body}
  })
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(size:if accepted{8pt}else{10pt},top-edge:if accepted{8pt}else{10pt})
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(center,[#strong([#it.supplement #it.counter.display(it.numbering).]) #it.body]))
  set table(inset:3pt,align:left+top)
  show table.cell:set text(size:if accepted{8pt}else{10pt},top-edge:if accepted{8pt}else{10pt})
  show table.cell:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt,top-edge:8pt)
  s("body");s("figures");s("tables")
  let sub(t,x,required:false)=if has(x) or required{
    block(width:100%,above:4pt,below:4pt,[#strong(t)— #if has(x){x}else{l([Belirtilmemiş.],[Not provided.])}])
  }
  if has(s("body")){
    heading(numbering:none,l([YAZAR BEYANI],[AUTHOR STATEMENT]))
    sub(l([Çıkar Çatışması],[Conflict of Interest]),if named{s("conflicts-of-interest")}else{g("blind_conflict_statement")},required:true)
    sub(l([Etik Kurul Onayı],[Ethics Committee Approval]),if named{s("ethics")}else{g("blind_ethics_statement")},required:true)
    sub(l([Yapay Zekâ Araçlarının Kullanımı],[Use of Artificial Intelligence Tools]),if named{s("ai-disclosure")}else{g("blind_ai_statement")},required:true)
    if accepted or named{
      sub(l([Finansman],[Funding]),if named{s("funding")}else{g("blind_funding_statement")},required:accepted)
      sub(l([Veri Erişilebilirliği],[Data Availability]),if named{s("data-availability")}else{g("blind_data_statement")},required:accepted)
      sub(l([Yazar Katkısı],[CRediT Author Contribution]),if named{s("author-contributions")}else{g("blind_contribution_statement")},required:accepted)
      if named{sub(l([Teşekkür],[Acknowledgment]),s("acknowledgements"),required:accepted)}
    }else{
      sub([Funding],g("blind_funding_statement"));sub([Data Availability],g("blind_data_statement"));sub([CRediT Author Contribution],g("blind_contribution_statement"))
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,l([KAYNAKLAR],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:1.2pt,entry-spacing:2pt,hanging-indent:14pt)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:l([Ek],[Appendix]))
    show heading.where(level:1):it=>context block(width:100%,sticky:true,above:8pt,below:4pt,strong([#l([Ek],[Appendix]) #counter(heading).display("A"). #it.body]))
    s("appendix")
  }
}

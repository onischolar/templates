#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show link:it=>it.body
  show: oni-figures.with(layout:p=>{
    let captions={
      p.caption
      if p.translated!=none{block(width:100%,above:2pt,sticky:p.above,align(center,text(size:8pt,top-edge:8pt,[(#p.translated)])))}
    }
    if p.above{captions;p.body}else{p.body;captions}
    if p.note!=none{block(above:3pt,p.note)}
    p.footnotes
  })
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let pv(k)=if named{g(k)}else{""}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let mode=g("export_part",d:"main")
  let combine(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:9pt*0.725,spacing:22.05pt,justify:true)
  let title(t)=if has(t){block(width:100%,sticky:true,below:11pt,{set par(justify:false);align(left,text(size:14pt,top-edge:14pt,weight:"bold",hyphenate:false,t))})}
  let nameinfo(eng:false)=if authors.len()>0{
    set par(first-line-indent:0pt,leading:1.35pt,spacing:3pt,justify:false)
    align(center,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super([\*])}]).join(", "))
    parbreak()
    let other=pv("affiliations_other").split(";").map(str.trim)
    for (i,u) in orgs.enumerate(){
      let v=if eng and i < other.len() and has(other.at(i)){other.at(i)}else{u}
      [#super(str(i+1)) #v];parbreak()
    }
    let ids=authors.map(a=>a.at("orcid",default:"")).filter(has)
    let emails=authors.map(a=>a.at("email",default:"")).filter(has)
    if ids.len()>0{[ORCID: #ids.join(", ")];parbreak()}
    if emails.len()>0{emails.join(", ");parbreak()}
    if has(pv("corresponding_phone")){[#if eng{[Phone of contact author:]}else{[İletişim yazarı telefon no:]} #pv("corresponding_phone")]}
  }
  let section(t,x)=if has(x){
    block(width:100%,sticky:true,above:5pt,below:3pt,strong(t))
    x;parbreak()
  }
  if mode=="title"{
    set text(size:11pt,top-edge:11pt)
    set par(first-line-indent:0pt,leading:1.65pt,spacing:5pt)
    strong[Türkçe makale başlığı:]
    block(width:100%,align(center,meta.title))
    strong[Yazar adları ve adres bilgileri:]
    nameinfo()
    v(15pt)
    if has(g("title_other")){
      strong[İngilizce makale başlığı:]
      block(width:100%,align(center,g("title_other")))
      strong[Yazar adları ve adres bilgileri:]
      nameinfo(eng:true)
    }
    return
  }
  if mode=="extended"{
    set page(paper:"us-letter",margin:(left:21mm,right:16mm,top:21mm,bottom:16mm))
    set par(first-line-indent:0pt,leading:1.35pt,spacing:4pt,justify:true)
    title(g("title_other",d:meta.title))
    section([Highlights:],s("highlights-en"))
    set figure(numbering:"A")
    set figure.caption(separator:[. ])
    show figure.where(kind:image):set figure(supplement:[Figure])
    show figure.where(kind:table):set figure(supplement:[Table])
    section([Graphical/Tabular Abstract],s("graphical-abstract"))
    section([Purpose:],s("abstract-objective"))
    section([Theory and Methods:],s("abstract-method"))
    section([Results:],s("abstract-results"))
    section([Conclusion:],s("abstract-conclusion"))
    if has(s("abstract-extended")){s("abstract-extended");parbreak()}
    if has(g("keywords_other")){[#strong[Keywords:] #g("keywords_other")]}
    return
  }
  title(meta.title)
  if named{nameinfo()}
  block(width:100%,{
    set par(leading:1.35pt,spacing:3pt,justify:true)
    section([Öne Çıkanlar],s("highlights"))
    section([Öz],combine(s("abstract"),s("abstract-tr")))
    if meta.keywords_list.len()>0{[#strong[Anahtar Kelimeler:] #meta.keywords_list.join(", ")];parbreak()}
    title(g("title_other"))
    section([Highlights],s("highlights-en"))
    section([Abstract],s("abstract-en"))
    if has(g("keywords_other")){[#strong[Key Words:] #g("keywords_other")]}
  })
  set heading(numbering:"1.1.")
  show heading:it=>context block(width:100%,sticky:true,above:9pt*1.725,below:12pt,{
    set text(size:9pt,top-edge:9pt,weight:"bold")
    set par(first-line-indent:0pt,justify:false)
    show regex("\\([^()]+\\)$"):set text(size:8pt,top-edge:8pt)
    [#if it.numbering!=none{counter(heading).display(it.numbering);[ ]}#if it.level>=4{underline(it.body)}else{it.body}]
  })
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure:set block(above:8pt,below:8pt)
  show figure.caption:set text(size:9pt,top-edge:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt,justify:false)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(center,[#strong([#it.supplement #it.counter.display(it.numbering).]) #it.body]))
  set table(align:left+top,inset:4pt,stroke:none)
  show table.cell:set text(size:9pt,top-edge:9pt,weight:"regular")
  show table.cell:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
  set math.equation(numbering:"(1)")
  show math.equation:set block(above:9pt,below:9pt)
  show footnote.entry:set text(size:8pt,top-edge:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt)
  section([Çalışmanın Katkısı (Contribution)],s("contribution"))
  s("body");s("figures");s("tables")
  if has(s("symbols")) or has(s("abbreviations")){heading([Simgeler (Symbols)]);s("symbols");s("abbreviations")}
  if named{section([Teşekkür (Acknowledgement)],s("acknowledgements"))}
  section([Finansman (Funding)],if named{s("funding")}else{g("blind_funding_statement")})
  section([Çıkar Çatışması (Conflict of Interest)],if named{s("conflicts-of-interest")}else{g("blind_conflict_statement")})
  section([Etik Onay (Ethics Approval)],if named{s("ethics")}else{g("blind_ethics_statement")})
  section([Yazar Katkısı (Author Contributions)],if named{s("author-contributions")}else{g("blind_contribution_statement")})
  section([Yapay Zekâ Beyanı (AI Disclosure)],if named{s("ai-disclosure")}else{g("blind_ai_statement")})
  section([Veri Erişimi (Data Availability)],if named{s("data-availability")}else{g("blind_data_statement")})
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[Kaynaklar (References)]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:1.35pt,entry-spacing:2pt,hanging-indent:5mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Ek])
    set figure(numbering:n=>numbering("A1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(counter(heading).get().first(),1),n))])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,above:12pt,below:4pt,strong([EK #counter(heading).display("A") (Appendix #counter(heading).display("A")): #it.body]))
    }
    s("appendix")
  }
  if ("graphical-abstract","abstract-objective","abstract-method","abstract-results","abstract-conclusion","abstract-extended").any(k=>has(s(k))){
    block(width:100%,above:12pt,emph[Grafik özeti ve genişletilmiş İngilizce özet ayrı dosya olarak dışa aktarılır. Dışa aktarma bölümünde İngilizce genişletilmiş özeti seçiniz.])
  }
}

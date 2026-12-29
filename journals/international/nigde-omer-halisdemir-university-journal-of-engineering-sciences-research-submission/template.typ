#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let tr=meta.lang_code=="tr"
  let l(t,e)=if tr{t}else{e}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let titlepage=g("export_mode",d:"main")=="title-page"
  let mode=g("export_mode",d:"main")
  let branch(k)=if named{s(k)}else{s(k+"-blind")}
  let org(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let primary=if contacts.len()>0{contacts}else if authors.len()>0{(authors.first(),)}else{()}
  let combine(a,b)=if has(a) and has(b){a;parbreak();b}else if has(a){a}else{b}
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"a4",margin:(x:15mm,top:30mm,bottom:25mm),columns:if titlepage{1}else{2},numbering:"1",footer:context align(right,counter(page).display("1")))
  set columns(gutter:10mm)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:5mm,all:true),leading:1.5pt,spacing:1.5pt)
  let field(t,b,required:false)=if has(b) or required{
    block(width:100%,sticky:true,above:7.5pt,below:3pt,strong(t))
    if has(b){b;parbreak()}
  }
  let tt(t,gray:false)=if has(t){
    block(width:100%,sticky:true,below:6pt,{
      set par(first-line-indent:0pt,justify:false,leading:2.1pt,spacing:2.1pt)
      align(center,text(size:14pt,weight:"bold",fill:if gray{luma(50%)}else{black},t))
    })
  }
  let titlepart()={
    tt(meta.title,gray:not tr)
    tt(if tr{g("title_en")}else{g("title_tr")},gray:tr)
    if authors.len()>0{
      block(width:100%,below:6pt,{
        set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
        align(center,text(size:12pt,weight:"bold",authors.enumerate().map(((i,a))=>[#a.name#super(str(i+1))#if a in primary{super[\*]}]).join([, ])))
      })
      for (i,a) in authors.enumerate(){
        if org(a).len()>0{block(width:100%,align(center,text(size:8pt,style:"italic",[#super(str(i+1)) #org(a).join("; ")])))}
      }
    }
  }
  let a=if tr{combine(s("abstract"),s("abstract-tr"))}else{combine(s("abstract"),s("abstract-en"))}
  let b=if tr{s("abstract-en")}else{s("abstract-tr")}
  let abst(t,c,k)={
    if has(c) or has(k){
      block(width:100%,sticky:true,below:3pt,strong(t))
      c
      if has(k){parbreak();block(width:100%,[#strong(if t==[Öz]{[Anahtar Kelimeler:]}else{[Keywords:]}) #k])}
    }
  }
  let abstractpart()=if has(a) or has(b) or meta.keywords_list.len()>0{
    block(width:100%,above:6pt,below:6pt,{
      set par(first-line-indent:0pt,leading:1.5pt,spacing:3pt)
      let k2=if tr{meta.keywords_en_list.join(", ")}else{g("keywords_tr")}
      grid(columns:(1fr,1fr),column-gutter:10mm,align:left+top,abst(l([Öz],[Abstract]),a,meta.keywords_list.join(", ")),abst(l([Abstract],[Öz]),b,k2))
    })
  }
  let info()=if named{
    for a in primary{if has(a.at("email",default:"")){[#l([Sorumlu yazar],[Corresponding author]): #a.email (#a.name)];parbreak()}}
    for (i,a) in authors.enumerate(){if has(a.at("orcid",default:"")){[#str(i+1) ORCID: #a.orcid];parbreak()}}
    s("correspondence")
    s("author-note")
    s("title-note")
  }
  if titlepage{
    titlepart()
    info()
    if named{field(l([Teşekkür],[Acknowledgements]),s("acknowledgements"));field(l([Finansman],[Funding]),s("funding"))}
    return
  }
  place(top,scope:"parent",float:true,clearance:6pt,{titlepart();abstractpart()})
  show footnote.entry:set text(size:8pt,top-edge:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.2pt,spacing:2pt)
  if named and (primary.any(a=>has(a.at("email",default:""))) or authors.any(a=>has(a.at("orcid",default:""))) or has(s("correspondence")) or has(s("author-note")) or has(s("title-note"))){
    footnote(numbering:"*",info())
    parbreak()
  }
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:6pt,below:3pt,sticky:true)
  show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:5).or(heading.where(level:6)):set text(size:10pt,weight:"regular",style:"italic")
  show link:set text(fill:blue)
  show ref:set text(fill:blue)
  set figure(numbering:"1",gap:3pt)
  show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%,above:3pt,below:3pt,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.5pt)
  show figure.caption:set align(center)
  show figure:set block(above:11.5pt,below:11.5pt)
  set table(align:center+horizon,inset:3pt)
  show table.cell:set text(size:8pt,top-edge:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set align(left)
  show math.equation.where(block:true):set block(above:11.5pt,below:11.5pt)
  show list:set list(marker:[•],indent:0pt,body-indent:7.5mm)
  s("body");s("tables");s("figures")
  let full=has(s("body"))
  field(l([Onam],[Consent]),branch("consent"))
  field(l([Veri erişilebilirliği],[Data availability]),branch("data-availability"))
  field(l([Notlar],[Notes]),s("notes"))
  field(l([CRediT yazar katkı beyanı],[CRediT authorship contribution statement]),branch("author-contributions"),required:full)
  if named{field(l([Teşekkür],[Acknowledgement]),s("acknowledgements"))}
  field(l([Finansman],[Funding]),branch("funding"))
  field(l([Çıkar çatışması],[Conflict of interest]),branch("competing-interests"),required:full)
  field(l([Etik beyan],[Ethical statement]),branch("ethics-statement"))
  if full or has(g("similarity_rate")){
    block(width:100%,sticky:true,above:7.5pt,below:3pt,[#strong(l([Benzerlik oranı (iThenticate):],[Similarity rate (iThenticate):])) #if has(g("similarity_rate")){g("similarity_rate");if not g("similarity_rate").ends-with("%"){[%]}}])
  }
  let ai=branch("ai-disclosure")
  let ai-title=l([Yazım sürecinde üretken yapay zekâ ve yapay zekâ destekli teknolojilerin kullanımına ilişkin beyan],[Declaration of generative artificial intelligence (AI) and AI-assisted technologies in the writing process])
  if has(ai){field(ai-title,ai)}else if full{
    field(ai-title,if g("ai_use",d:"not-used")=="not-used"{l([Yazarlar bu çalışmanın hazırlanmasında herhangi bir yapay zekâ aracı kullanmamıştır.],[The authors did not use any artificial intelligence tools in the preparation of this work.])},required:true)
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,l([Kaynaklar],[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:5mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:l([Ek],[Appendix]))
    set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
    show heading.where(level:1):h=>{
      for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      context block(width:100%,sticky:true,above:11.5pt,below:3pt,strong([#l([Ek],[Appendix]) #counter(heading).display("A") #h.body]))
    }
    s("appendix")
  }
}

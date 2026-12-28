#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let tr=meta.lang.starts-with("tr")
  let l(a,b)=if tr{a}else{b}
  let up(v)=if tr{upper(v.replace("i","İ").replace("ı","I"))}else{upper(v)}
  show: oni-academic-defaults.with(continued:(none,l([(devam)],[ (continued)]),l([(devam)],[ (continued)])),repeat-caption:true)
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let combine(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:35mm,bottom:30mm,x:30mm),numbering:none)
  set text(font:latin-serif,size:11pt,top-edge:11pt,bottom-edge:0pt)
  set par(leading:1.65pt,spacing:1.65pt,first-line-indent:(amount:6.35mm,all:true),justify:true)
  set footnote(numbering:n=>"*"*n)
  show footnote.entry:set text(size:9pt,top-edge:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.35pt,spacing:3pt)
  block(width:100%,above:25.3pt,below:25.3pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:2.1pt)
    align(center,text(size:14pt,top-edge:14pt,weight:"bold",hyphenate:false,up(meta.title)))
  })
  if authors.len()>0{
    block(width:100%,below:37.95pt,{
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      for a in authors{
        let u=units(a)
        let orcid=a.at("orcid",default:"")
        let email=a.at("email",default:"")
        align(right,text(size:12pt,top-edge:12pt,weight:"bold",style:"italic",[
          #a.name
          #if u.len()>0 or has(email){footnote([#u.join("; ") #if has(email){[ #email]} #if a.at("corresponding",default:false){l([ (Sorumlu yazar)],[ (Corresponding author)])}])}
          #if has(orcid){text(size:9pt,top-edge:9pt,link(if orcid.starts-with("http"){orcid}else{"https://orcid.org/"+orcid},[ORCID]))}
        ]))
        parbreak()
      }
    })
  }
  set heading(numbering:"1.1.")
  let abs(title,a,klabel,k)=if has(a) or has(k){
    block(width:100%,inset:(x:5mm),above:11.5pt,below:11.5pt,{
      set text(size:10pt,top-edge:10pt)
      set par(first-line-indent:0pt,leading:1.5pt,spacing:11.5pt,justify:true)
      if has(a){[#strong(title) #a];parbreak()}
      if has(k){[#strong(klabel) #k]}
    })
  }
  abs(l([Özet:],[Abstract:]),s("abstract"),l([Anahtar Kelimeler:],[Keywords:]),meta.keywords_list.join(", "))
  if has(g("title_other")){block(width:100%,sticky:true,align(center,text(size:10pt,top-edge:10pt,weight:"bold",g("title_other"))))}
  let other=if tr{s("abstract-en")}else{s("abstract-tr")}
  let extra=if tr{s("abstract-tr")}else{s("abstract-en")}
  abs(l([Abstract:],[Özet:]),combine(other,extra),l([Keywords:],[Anahtar Kelimeler:]),g("keywords_other"))
  if has(s("highlights")){block(width:100%,sticky:true,strong(l([Öne Çıkanlar],[Highlights])));s("highlights");parbreak()}
  if has(s("contribution")){block(width:100%,sticky:true,strong(l([Araştırmanın Katkısı],[Contribution to the field])));s("contribution");parbreak()}
  show heading:it=>context block(width:100%,sticky:true,above:15pt,below:4pt,{
    set par(first-line-indent:0pt,justify:false)
    set text(size:11pt,top-edge:11pt,weight:"bold",style:if it.level>=3{"italic"}else{"normal"})
    [#if it.numbering!=none{counter(heading).display(it.numbering);[ ]}#if it.level==1 and it.body.func()==text{up(it.body.text)}else if it.level==1{upper(it.body)}else{it.body}]
  })
  show heading.where(level:4):set heading(numbering:none)
  set figure(numbering:"1",gap:6pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.caption:set text(size:11pt,top-edge:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(center,{
    if it.kind==table{strong([#it.supplement #it.counter.display(it.numbering). #it.body])}
    else{emph([#strong([#it.supplement #it.counter.display(it.numbering):]) \ #it.body])}
  }))
  set table(align:left+top,inset:4pt,stroke:.5pt)
  show table.cell:set text(size:10pt,top-edge:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set math.equation(numbering:"(1)")
  show math.equation:set block(above:12.65pt,below:12.65pt)
  s("body");s("figures");s("tables")
  if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1.",supplement:l([Ek],[Appendix]))
    set figure(numbering:n=>numbering("A1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(counter(heading).get().first(),1),n))])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,above:12pt,below:4pt,strong([#l([EK],[APPENDIX]) #counter(heading).display("A"): #it.body]))
    }
    s("appendix")
  }
  let statement(t,x,required:false)=if has(x) or required{
    heading(numbering:none,t)
    if has(x){x}else{l([Belirtilmedi.],[Not provided.])}
    parbreak()
  }
  if named{statement(l([TEŞEKKÜR],[ACKNOWLEDGEMENTS]),s("acknowledgements"))}
  statement(l([FİNANSMAN],[FUNDING]),if named{s("funding")}else{g("blind_funding_statement")})
  statement(l([ÇIKAR ÇATIŞMASI],[CONFLICT OF INTEREST]),if named{s("conflicts-of-interest")}else{g("blind_conflict_statement")},required:has(s("body")))
  statement(l([YAZAR KATKISI],[AUTHOR CONTRIBUTION]),if named{s("author-contributions")}else{g("blind_contribution_statement")},required:has(s("body")))
  statement(l([ETİK ONAY],[ETHICS APPROVAL]),if named{s("ethics")}else{g("blind_ethics_statement")})
  statement(l([VERİ ERİŞİMİ],[DATA AVAILABILITY]),if named{s("data-availability")}else{g("blind_data_statement")})
  statement(l([YAPAY ZEKÂ BEYANI],[AI DISCLOSURE]),if named{s("ai-disclosure")}else{g("blind_ai_statement")})
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,l([KAYNAKLAR],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:1.65pt,hanging-indent:6mm)}else{s("bib_manual")}
  }
}

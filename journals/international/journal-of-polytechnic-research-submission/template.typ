#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let tr=meta.lang.starts-with("tr")
  let l(a,b)=if tr{a}else{b}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let up(v)=upper(v.replace("i","İ").replace("ı","I"))
  let title-tr=if tr{meta.title}else{g("title_tr")}
  let title-en=if tr{g("title_en")}else{meta.title}
  let first-title=if tr{title-tr}else{title-en}
  let keys-tr=if tr{meta.keywords_list}else{g("keywords_tr").split(",").map(str.trim).filter(has)}
  let keys-en=if tr{meta.keywords_en_list}else{meta.keywords_list}
  set document(title:meta.title,author:authors.map(a=>a.name))
  show: oni-academic-defaults
  show: oni-figures
  set page(paper:"a4",margin:25mm,numbering:"1")
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:l("tr","en"),hyphenate:false)
  set par(leading:1.8pt,spacing:7.8pt,justify:true)
  let article=if g("article_type")=="review"{l([Tarama Makalesi],[Review Article])}else if g("article_type")=="technical"{l([Teknik Not],[Technical Note])}else{l([Araştırma Makalesi],[Research Article])}
  let ethics=if named{s("ethics-statement")}else{s("ethics-statement-blind")}
  let ets=if has(ethics){ethics}else if g("ethics_status")=="not-required"{l([Bu makalenin yazar(lar)ı çalışmalarında kullandıkları materyal ve yöntemlerin etik kurul izni ve/veya yasal-özel bir izin gerektirmediğini beyan ederler.],[The author(s) of this article declare that the materials and methods used in this study do not require ethical committee permission and/or legal-special permission.])}else{none}
  let conflicts=if named{s("competing-interests")}else{s("competing-interests-blind")}
  let cs=if has(conflicts){conflicts}else if g("conflict_status")=="none"{l([Bu çalışmada herhangi bir çıkar çatışması yoktur.],[There is no conflict of interest in this study.])}else{none}
  let summary-section(label,c)=if has(c){
    block(width:100%,sticky:true,above:3pt,below:3pt,strong(label))
    block(width:100%,text(size:10pt,style:"italic",c))
  }
  // The first file page is the journal's own summary sheet, not an article abstract.
  let conclusion=(s("abstract-conclusion"),s("abstract-conclusions")).filter(has).join([ ])
  let summary=(("highlights",l([Önemli noktalar (Highlights)],[Highlights])),("graphical-abstract-text",l([Grafik Özet (Graphical Abstract)],[Graphical Abstract])),("abstract-objective",l([Amaç (Aim)],[Aim])),("abstract-methods",l([Tasarım ve Yöntem (Design & Methodology)],[Design & Methodology])),("abstract-originality",l([Özgünlük (Originality)],[Originality])),("abstract-results",l([Bulgular (Findings)],[Findings])))
  if has(s("body")) or summary.any(v=>has(s(v.first()))) or has(conclusion) or has(s("graphical-abstract")) or has(s("abstract")){
    align(center,text(size:16pt,first-title))
    if tr and has(title-en){v(5pt);align(center,text(size:16pt,title-en))}
    {
      set text(size:10pt)
      set par(leading:1.5pt,spacing:4.5pt)
      set figure(numbering:none)
      show figure.caption:set text(size:10pt)
      for (k,label) in summary{
        if k=="graphical-abstract-text"{
          if has(s(k)) or has(s("graphical-abstract")){
            summary-section(label,s(k))
            if not has(s(k)){strong(label);parbreak()}
            s("graphical-abstract")
          }
        }else{summary-section(label,s(k))}
      }
      summary-section(l([Sonuç (Conclusion)],[Conclusion]),conclusion)
      summary-section(l([Etik Standartların Beyanı (Declaration of Ethical Standards)],[Declaration of Ethical Standards]),ets)
    }
    pagebreak(weak:true)
  }
  for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
  align(right,text(size:10pt,article))
  align(center,text(size:14pt,weight:"bold",first-title))
  if authors.len()>0{
    align(center,authors.map(a=>a.name).join(", "))
    let units=authors.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
    for u in units{align(center,text(size:10pt,u))}
    for a in authors{
      if has(a.at("email",default:"")){align(center,text(size:10pt,link("mailto:"+a.email,a.email)))}
      if has(a.at("orcid",default:"")){align(center,text(size:10pt,[ORCID: #a.orcid]))}
    }
  }
  let body-abstract=s("abstract")
  let main-explicit=s(l("abstract-tr","abstract-en"))
  let main-abs=(body-abstract,main-explicit).filter(has).dedup().join(parbreak())
  let other-abs=s(l("abstract-en","abstract-tr"))
  let abst(label,body,keys,ttl:none)=if has(body) or keys.len()>0{
    if has(ttl){align(center,text(size:14pt,weight:"bold",ttl))}
    block(width:100%,sticky:true,above:8pt,below:4pt,strong(label))
    body
    if keys.len()>0{parbreak();block(width:100%,above:6pt,[#strong(if label==[ÖZET]{[Anahtar Kelimeler:]}else{[Keywords:]}) #keys.join(", ")])}
  }
  abst(l([ÖZET],[ABSTRACT]),main-abs,l(keys-tr,keys-en))
  abst(l([ABSTRACT],[ÖZET]),other-abs,l(keys-en,keys-tr),ttl:l(title-en,title-tr))
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:10pt,below:6pt,sticky:true)
  show heading.where(level:1):h=>if tr{
    show regex("[iı]"):t=>up(t.text)
    show text:upper
    h
  }else{show text:upper;h}
  set figure(gap:5pt,placement:none)
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure.where(kind:table):set figure(supplement:l([Çizelge],[Table]))
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%,above:5pt,below:5pt)
  show figure.caption:set align(left)
  set table(align:left+top,inset:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:10pt)
  s("body")
  let section(label,c)=if has(c){heading(numbering:none,label);c;parbreak()}
  section(l([SİMGELER VE KISALTMALAR (NOMENCLATURE)],[NOMENCLATURE]),(s("symbols"),s("abbreviations")).filter(has).join(parbreak()))
  if named{section(l([TEŞEKKÜR (ACKNOWLEDGEMENT)],[ACKNOWLEDGEMENT]),s("acknowledgements"));section(l([FİNANSMAN (FUNDING)],[FUNDING]),s("funding"))}
  section(l([ETİK STANDARTLARIN BEYANI (DECLARATION OF ETHICAL STANDARDS)],[DECLARATION OF ETHICAL STANDARDS]),ets)
  if named{section(l([YAZAR KATKILARININ BEYANI (AUTHORS' CONTRIBUTIONS)],[AUTHORS' CONTRIBUTIONS]),s("author-contributions"))}
  section(l([ÇIKAR ÇATIŞMASININ BEYANI (CONFLICT OF INTEREST)],[CONFLICT OF INTEREST]),cs)
  section(l([VERİ ERİŞİMİ (DATA AVAILABILITY)],[DATA AVAILABILITY]),s("data-availability"))
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,l([KAYNAKLAR (REFERENCES)],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:4pt)}
    else{s("bib_manual")}
  }
  if has(s("appendix")){
    heading(numbering:none,l([EKLER (APPENDICES)],[APPENDICES]))
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:l([Ek],[Appendix]))
    for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
    set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
    show heading.where(level:1):h=>{
      for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      block(width:100%,sticky:true,above:10pt,below:6pt,strong([#l([EK],[APPENDIX]) #context counter(heading).display(h.numbering) #h.body]))
    }
    s("appendix")
  }
}

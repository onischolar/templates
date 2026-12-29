#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let tr=meta.lang.starts-with("tr")
  let mode=g("export_mode",d:"main")
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let primary=if contacts.len()>0{contacts.first()}else if authors.len()>0{authors.first()}else{none}
  let aff(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  let fin(k)=if named{s(k)}else{s(k+"-blind")}
  let local(e,m)=if tr{m}else{e}
  let section(t,c)=if has(c){heading(numbering:none,t);c;parbreak()}
  let note-counter=counter("ils-endnote")
  let combine(a,b)=if has(a) and has(b){a;parbreak();b}else if has(a){a}else{b}
  let appendix=s("appendix")
  let appendix-count=if has(appendix){appendix.at("children",default:(appendix,)).filter(x=>x.func()==heading and x.depth==1).len()}else{0}
  let one-appendix=appendix-count==1
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  show ref:r=>context if one-appendix and r.element!=none and r.element.func()==heading and r.element.level==1 and r.element.numbering=="A.1"{
    link(r.target,local([Appendix],[Ek]))
  }else{r}
  set page(width:160mm,height:235mm,margin:(x:20mm,top:30mm,bottom:20mm),numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,lang:if tr{"tr"}else{"en"},region:if tr{"TR"}else{"GB"})
  set par(justify:true,first-line-indent:(amount:7.5mm,all:true),leading:1.5pt,spacing:7.5pt)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:18pt,below:7.5pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(justify:false)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:3):set align(left)
  show heading.where(level:4):it=>[#strong[#it.body.] #h(.2em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]] #h(.2em)]
  show heading.where(level:6):set text(style:"italic",size:10pt)
  show quote.where(block:true):q=>block(width:100%,inset:(left:.5in,right:0pt),above:19pt,below:19pt,{
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:true)
    q.body
    if q.attribution!=none{parbreak();align(right,[— #q.attribution])}
  })
  set figure(numbering:"1",gap:6pt)
  set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:local([Table],[Tablo]))
  show figure.where(kind:image):set figure(supplement:local([Figure],[Şekil]))
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show figure.caption:c=>context block(width:100%,sticky:true,below:6pt,align(left,{
    strong([#c.supplement #if c.numbering!=none{c.counter.display(c.numbering)}])
    linebreak()
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  let endnotes(include-manual:true)=if include-manual{section(local([Notes],[Notlar]),s("notes"))}
  let required(t,c)={heading(numbering:none,t);if has(c){c;parbreak()}}
  let title(t,size:10pt)=if has(t){block(width:100%,sticky:true,above:10pt,below:14pt,{set par(first-line-indent:0pt,justify:false,leading:size*.15,spacing:size*.15);align(center,text(font:("Times New Roman",)+latin-serif,size:size,weight:"bold",t))})}
  let titlepart()={
    title([#meta.title#if named and has(s("title-note")){footnote(numbering:"*",s("title-note"))}],size:20pt)
    if named{
      align(center,{
        set par(first-line-indent:0pt,leading:1.65pt,spacing:3pt,justify:false)
        for a in authors{
          block(text(size:10pt,weight:"bold",[#a.name#if a==primary{super[\*]}#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}]))
        }
        for (i,u) in units.enumerate(){parbreak();[#super(str(i+1)) #u]}
        for a in authors{
          if has(a.at("orcid",default:"")){parbreak();[#a.name: ORCID #link(if a.orcid.starts-with("https://"){a.orcid}else{"https://orcid.org/"+a.orcid},a.orcid)]}
          if has(a.at("email",default:"")){
            parbreak()
            if aff(a).len()>0{super(aff(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}
            link("mailto:"+a.email,a.email)
          }
        }
        if has(g("ror_id")){parbreak();[ROR: #g("ror_id")]}

        if has(s("correspondence")){parbreak();s("correspondence")}
        if has(s("author-note")){parbreak();s("author-note")}
      })
    }
  }
  let abst(c,keys,turkish:false)=if has(c) or has(keys){
    if has(c){
      block(width:100%,above:10pt,sticky:true,align(center,strong(if turkish{[ÖZ]}else{[ABSTRACT]})))
      block(width:100%,{
        set text(lang:if turkish{"tr"}else{"en"},size:8pt,top-edge:8pt)
        set par(first-line-indent:0pt,leading:1.65pt,spacing:6pt)
        c
      })
    }
    if has(keys){block(width:100%,above:6pt,below:12pt,text(size:8pt,[#strong(if turkish{[Anahtar Sözcükler:]}else{[Keywords:]}) #keys]))}
  }
  if mode=="title-page"{titlepart();endnotes(include-manual:false)}
  else{
    titlepart()
    let native=if tr{combine(s("abstract"),s("abstract-tr"))}else{combine(s("abstract"),s("abstract-en"))}
    let translated=if tr{s("abstract-en")}else{s("abstract-tr")}
    let keys=meta.keywords_list.join(", ")
    let keys2=if tr{meta.keywords_en_list.join(", ")}else{g("keywords_tr").replace(";",",")}
    abst(native,keys,turkish:tr)
    let translated-title=if tr{g("title_en")}else{g("title_tr")}
    if has(translated-title){title(translated-title,size:20pt)}
    abst(translated,keys2,turkish:not tr)
    let ethics=fin("ethics-statement")
    let methods-h(h)={
      let c=h.body
      c.has("text") and lower(c.text) in ("yöntem","yontem","method","methods","methodology","materials and methods","material and method","araştırma yöntemi")
    }
    if has(s("body")){
      let b=s("body")
      let nodes=b.at("children",default:(b,))
      let match=nodes.any(x=>x.func()==heading and methods-h(x))
      {
        show heading.where(level:1):it=>{
          it
          if has(ethics) and methods-h(it){
            block(width:100%,above:7.5pt,below:7.5pt,{
              set par(first-line-indent:(amount:7.5mm,all:true),justify:true)
              set text(weight:"regular")
              set align(left)
              ethics
            })
          }
        }
        oni-run-in-headings(b)
      }
      if has(ethics) and not match{section(local([Method: Ethics Committee Decision],[Yöntem: Etik Kurul Kararı]),ethics)}
    }
    s("tables")
    s("figures")
    section(local([Informed Consent],[Bilgilendirilmiş Onam]),fin("consent"))
    if named{section(local([Acknowledgements],[Teşekkür]),s("acknowledgements"));section(local([Funding],[Finansman]),s("funding"))}
    if has(s("body")){required(local([Conflict of Interest],[Çıkar Çatışması]),fin("competing-interests"))}else{section(local([Conflict of Interest],[Çıkar Çatışması]),fin("competing-interests"))}
    section(local([Data Availability Statement],[Veri Erişilebilirliği]),fin("data-availability"))
    if has(s("body")){required(local([Authors’ Contributions],[Yazar Katkısı]),fin("author-contributions"))}else{section(local([Authors’ Contributions],[Yazar Katkısı]),fin("author-contributions"))}
    section(local([Declaration of Generative AI Use],[Yapay Zekâ Kullanımı]),fin("ai-disclosure"))
    endnotes()
    if has(s("bibliography")) or has(s("bib_manual")){
      pagebreak(weak:true)
      heading(numbering:none,local([References],[Kaynakça]))
      if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:.5in)}else{s("bib_manual")}
    }
    section(local([Ethics Committee Decision],[Etik Kurul Kararı]),ethics)
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:local([Appendix],[Ek]))
      set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
      set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
      show heading.where(level:1):h=>{
        pagebreak(weak:true)
        for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
        block(width:100%,sticky:true,above:18pt,below:7.5pt,context align(center,strong([#local([Appendix],[Ek])#if not one-appendix{[ #counter(heading).display("A")]} #h.body])))
      }
      oni-run-in-headings(s("appendix"))
    }
  }
}

#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(continued:(none,"(cont)","(cont)"),repeat-caption:true)
  let s(k)=slots.at(k,default:[])
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let hr=meta.at("manuscript_language",default:"hr")=="hr"
  let tr(a,b)=if hr{a}else{b}
  let mode=meta.at("export_part",default:"manuscript")
  let au=meta.authors
  let fig=tr("Slika","Figure")
  let tbl=tr("Tablica","Table")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:if hr{"hr"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:15.6pt,spacing:20pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:5pt)
  show heading:set block(sticky:true,above:16pt,below:8pt)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:fig)
  show figure.where(kind:table):set figure(supplement:tbl)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true,above:6pt,below:6pt)
  set table(align:left+top)
  show table:set par(justify:false,first-line-indent:0pt,leading:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  set footnote.entry(separator:[]) if mode=="figure-legends"
  show footnote.entry:entry=>context{if not (mode in ("tables","figure-legends")) or not query(<cji-source-footnote>).any(m=>m.value==entry.note.location()){entry}}
  set math.equation(numbering:"(1)")
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[#tr("Prilog","Appendix") #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let field(title,body)=if has(body){heading(level:1,numbering:none,title);body}
  let titlepage(label:true)={
    align(center,text(size:14pt,weight:"bold",meta.title))
    if label{align(center,tr("NASLOVNICA","TITLE PAGE"))}
    parbreak()
    let a=p("article_type")
    let types=("Original Article":"Izvorni znanstveni rad","Review Article":"Pregledni rad","Case Report":"Prikaz slučaja","Research Letter":"Istraživačko pismo","Letter to the Editor":"Pismo uredniku","Clinical Practice Guideline":"Klinička smjernica")
    if has(a){if hr{types.at(a,default:a)}else{a}}
    if not meta.is_blind{
      parbreak()
      let af=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
      for (i,a) in au.enumerate(){
        if i>0{[, ]}
        a.name
        let x=a.at("affiliation",default:"")
        if has(x){super(str(af.position(v=>v==x)+1))}
      }
      if has(p("degree_list")){parbreak();p("degree_list")}
      parbreak()
      for (i,x) in af.enumerate(){[#super(str(i+1)) #x];parbreak()}
      for a in au.filter(a=>a.at("corresponding",default:false)){
        [#tr("Autor za dopisivanje","Corresponding author"): #a.name]
        if has(a.at("email",default:"")){[ — #a.email]}
        parbreak()
      }
    }
    if has(p("word_count")){[#tr("Broj riječi","Word count"): #p("word_count")]}
  }
  let abstractpart()={
    if has(s("abstract")) or ("abstract-background","abstract-methods","abstract-results","abstract-conclusion").any(k=>has(s(k))){
      heading(level:1,numbering:none,tr("Sažetak","Abstract"))
      s("abstract")
      for (k,l) in (("abstract-background",tr("Cilj","Aim")),("abstract-methods",tr("Metode","Methods")),("abstract-results",tr("Rezultati","Results")),("abstract-conclusion",tr("Zaključci","Conclusions"))){
        if has(s(k)){parbreak();[*#l:* #s(k)]}
      }
    }
    if meta.keywords_list.len()>0{parbreak();[*#tr("Ključne riječi","Keywords"):* #meta.keywords_list.join(", ")]}
    field(tr("Ključne poruke","Key points"),s("highlights"))
  }
  let capture(body,only:false)={
    show figure:f=>context{
      if f.kind in (image,table){
        let q=oni-parts(f)
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        let label=if f.numbering==none{none}else{numbering(f.numbering,n)}
        pdf.artifact([#metadata((kind:f.kind,body:if q==none{f.body}else{q.body},title:if q==none{if f.caption==none{none}else{f.caption.body}}else{q.title},translated:if q==none{none}else{q.translated},note:if q==none{none}else{q.note},label:label))<cji-parts>])
        if not only{
          if f.kind==image{
            block(width:100%,above:6pt,below:6pt,[#fig #label — #tr("opis na kraju rukopisa; izvornu sliku priložite zasebno.","legend at the end; submit the original image separately.")])
          }else{
            block(width:100%,above:6pt,below:6pt,[#tbl #label — #tr("na kraju rukopisa; dostupan i zasebni izvoz tablica.","see the end of the manuscript or the separate Tables export.")])
          }
        }
      }else if not only{f}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,label:none))<cji-parts>#if not only{block(above:6pt,below:6pt,tr("Tablica bez broja — na kraju rukopisa ili u zasebnom izvozu tablica.","Unnumbered table — see the end of the manuscript or the separate Tables export."))}])
    if only{
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<cji-source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(body)
    }else{body}
  }
  let appendices()=if has(s("appendix")){
    if mode in ("manuscript","complete"){pagebreak(weak:true)}
    heading(level:1,numbering:none,tr("Prilozi","Appendices"))
    counter(heading).update(0)
    set heading(numbering:"A.1")
    let app(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:app)
    show figure.where(kind:table):set figure(numbering:app)
    set math.equation(numbering:n=>[(#app(n))])
    show heading.where(level:1,numbering:"A.1"):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  let maincontent()={
    field(tr("Uvod","Introduction"),s("introduction"))
    s("body")
    field(tr("Zaključak","Conclusion"),s("conclusion"))
  }
  if mode=="title-page"{titlepage()}
  else if mode=="cover-letter"{
    titlepage(label:false)
    if not meta.is_blind{field(tr("Izjave za popratno pismo","Cover-letter declarations"),p("cover_notes"))}
  }
  else if mode=="supplement"{
    align(center,text(weight:"bold",meta.title))
    field(tr("Dodatni materijal","Supplementary material"),s("supplementary"))
  }else{
    if mode in ("manuscript","complete"){
      if mode=="complete"{titlepage();pagebreak(weak:true)}
      else{titlepage(label:false)}
      abstractpart()
      if has(s("abstract")) or meta.keywords_list.len()>0{pagebreak(weak:true)}
      capture(maincontent())
      if not meta.is_blind{
        if ("acknowledgements","funding","conflict-of-interest").any(k=>has(s(k))){
          pagebreak(weak:true)
          field(tr("Zahvale","Acknowledgments"),s("acknowledgements"))
          field(tr("Financiranje","Funding"),s("funding"))
          field(tr("Sukob interesa","Conflicts of interest"),s("conflict-of-interest"))
        }
        if has(p("cover_notes")){
          parbreak()
          if mode=="complete"{field(tr("Izjave za popratno pismo","Cover-letter declarations"),p("cover_notes"))}
          else{tr("Izjave o etici i pristanku nalaze se u izvozu popratnog pisma.","Ethics, consent and disclosures are available in the Cover letter export.")}
        }
      }
      if has(s("bibliography")){pagebreak(weak:true);field(tr("Literatura","References"),s("bibliography"))}
      capture({appendices();s("tables");s("figures")})
      if mode!="complete" and has(s("supplementary")){parbreak();tr("Dodatni materijal izvozi se zasebno. Odaberite izvoz „Dodatni materijal”.","Supplementary material is submitted separately. Choose the Supplementary material export.")}
    }else{
      // Process source without printing it, preserving reference and figure order.
      if has(meta.title){strong(meta.title);parbreak()}
      capture({maincontent();appendices();s("tables");s("figures")},only:true)
    }
    context{
      let rows=query(<cji-parts>).map(m=>m.value)
      if mode in ("tables","complete","manuscript"){
        for (i,a) in rows.filter(x=>x.kind==table).enumerate(){
          if mode!="tables" or i>0{pagebreak(weak:true)}
          let cap=if a.label!=none{[#tbl #a.label. #if a.title!=none{a.title}]}
          if cap!=none{
            show figure.where(kind:table):set block(breakable:true)
            figure(a.body,kind:table,caption:cap,numbering:none,outlined:false,supplement:[])
          }else{
            show figure.where(kind:table):set block(breakable:measure(a.body,width:159mm).height>235mm)
            figure(a.body,kind:table,caption:none,numbering:none,outlined:false)
          }
          if a.translated!=none{block(a.translated)}
          if a.note!=none{block(a.note)}
        }
      }
      if mode in ("manuscript","complete","figure-legends"){
        let images=rows.filter(x=>x.kind==image)
        if images.len()>0 or has(s("figure-legends")){
          if mode!="figure-legends"{pagebreak(weak:true)}
          heading(level:1,numbering:none,tr("Opisi slika","Figure legends"))
          for a in images{
            block(width:100%,above:6pt,below:6pt,[#fig #a.label. #if a.title!=none{a.title}])
            if a.translated!=none{block(a.translated)}
            if a.note!=none{block(a.note)}
            if mode=="complete"{align(center,a.body)}
          }
          s("figure-legends")
        }
      }
    }
    if mode=="complete" and has(s("supplementary")){pagebreak(weak:true);field(tr("Dodatni materijal","Supplementary material"),s("supplementary"))}
  }
}

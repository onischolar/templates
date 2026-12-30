#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"manuscript")
  let font=("Calibri","Carlito")+latin-sans
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(width:450.75pt,height:623.7pt,margin:(left:45.1pt,right:45.65pt,top:70pt,bottom:49.6pt),numbering:none,
    header:context {set text(font:font,size:8.5pt,fill:rgb("#4d4d4d"));[FOLIA GEOGRAPHICA #h(1fr) • Paper Template •]})
  set text(font:font,size:9pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5pt,spacing:6pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:10.5pt,weight:"bold")
  show heading:set block(above:14pt,below:6pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,above:14pt,below:6pt,sticky:true,strong(upper(h.body)))
  show heading.where(level:2):set text(size:9pt,weight:"bold")
  show heading.where(level:3):set text(size:9pt,weight:"regular",style:"italic")
  set figure(gap:4.8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:4.8pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:true,align(center,{
    if c.numbering!=none{c.supplement;[ ];context c.counter.display(c.numbering);[ ]}
    if c.supplement==[Fig.]{text(weight:"regular",c.body)}else{c.body}
  }))
  set table(align:left+top,inset:(x:2pt,y:3pt))
  show table.cell:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(leading:4pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show:oni-figures.with(layout:p=>{
    if p.kind==table{p.words;p.captions;p.body}else{p.captions;p.body}
    if has(p.note){align(center,emph(p.note))}
    p.footnotes
  })
  let section(t,k,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,t);s(k);parbreak()}
  let title()=if has(meta.title){
    block(width:100%,inset:(left:35.45pt,right:17pt),below:6pt,sticky:true,{
      set par(justify:false,leading:2pt)
      text(size:12pt,weight:"bold",upper(meta.title))
      if has(g("subtitle")){parbreak();text(size:11pt,weight:"bold",g("subtitle"))}
    })
  }
  let identity()=if named and au.len()>0{
    let corr=au.enumerate().filter(((i,a))=>a.at("corresponding",default:false))
    if corr.len()==0{corr=au.enumerate().filter(((i,a))=>has(a.at("email",default:""))).slice(0,calc.min(1,au.enumerate().filter(((i,a))=>has(a.at("email",default:""))).len()))}
    block(width:100%,below:6pt,sticky:true,{
      set text(size:10pt,weight:"bold");set par(justify:false,leading:4pt)
      au.enumerate().map(((i,a))=>[#a.name#super(numbering("A",i+1)+if corr.any(x=>x.first()==i){"*"}else{""})]).join(", ")
    })
    for (i,a) in au.enumerate(){
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block(width:100%,below:3pt,{
        set text(size:7.5pt);set par(first-line-indent:0pt,justify:false,leading:6.5pt)
        strong(numbering("A",i+1)+if corr.any(x=>x.first()==i){"*"}else{""});[ ]
        let fields=units+ (a.at("address",default:""),a.at("orcid",default:"")).filter(has)
        fields.join(", ")
        if has(a.at("present_address",default:"")){linebreak();[Present address: #a.present_address]}
        if has(a.at("email",default:"")){linebreak();emph(a.email)}
      })
    }
    s("author-details")
    if corr.len()>0{block(width:100%,below:6pt,{set text(size:7.5pt);[Corresponding author contact: #corr.map(x=>[ #x.last().name#if has(x.last().at("email",default:"")){[, #x.last().email]}]).join("; ")]})}
  }
  let identification()={
    set text(font:("Arial",)+latin-sans)
    title();identity()
    if named{section([ACKNOWLEDGEMENT],"acknowledgements");section([Grant support],"funding")}
  }
  let abstract-block()={
    let parts=(("abstract-objective","Objective"),("abstract-methods","Study Design/Methodology/Approach"),("abstract-findings","Findings"),("abstract-originality","Originality/Value"))
    if has(s("abstract")) or parts.any(x=>has(s(x.first()))) or meta.keywords_list.len()>0{
      block(width:100%,inset:(left:35.45pt,right:17pt),below:6pt,{
        set par(leading:5pt,spacing:4pt)
        if has(s("abstract")) or parts.any(x=>has(s(x.first()))){strong[Abstract];parbreak();if has(s("abstract")){s("abstract");parbreak()}}
        for (k,t) in parts{if has(s(k)){emph(t+": ");s(k);parbreak()}}
        if meta.keywords_list.len()>0{strong[Key words];parbreak();meta.keywords_list.join(", ")}
      })
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[REFERENCES]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:5pt,entry-spacing:6pt,hanging-indent:28.35pt)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let ap=s("appendix");let parts=ap.at("children",default:(ap,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h=>block(width:100%,above:14pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        set figure(numbering:n=>numbering("A.1",i+1,n));set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[Appendix]}
        parts.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:parts.len())).join()
      }
    }
  }
  let declaration()={
    set page(paper:"a4",margin:(x:85.05pt,top:49.65pt,bottom:63.8pt),header:none,numbering:none)
    set text(font:("Arial",)+latin-sans,size:10pt)
    set par(leading:4pt,spacing:8pt,justify:false)
    align(center,text(size:18pt,weight:"bold")[DECLARATION OF PAPER AUTHORSHIP])
    [The authors of the manuscript on behalf of which this declaration is issued:]
    if named{
      for (i,a) in au.enumerate(){block(width:100%,[#(i+1). #a.name#if has(a.at("affiliation",default:"")){[, #a.affiliation]}#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("email",default:"")){[, #a.email]}])}
    }
    let selected=au.filter(a=>a.at("corresponding",default:false))
    let corr=if selected.len()>0{selected.first().name}else{""}
    [Signed corresponding author: #corr (Name and Surname), on behalf of my and on behalf of the other above listed co-authors, who did this act authorized, solemnly I declare that we are the authors and sole owners of the manuscript entitled:]
    parbreak();strong(meta.title);parbreak()
    [We present in manuscript all original sources of incoming materials and also we declare that we have the consent of their authors for their publication in International Scientific Journal FOLIA GEOGRAPHICA (ISSN 1336-6157 print, 2454-1001 electronic version).]
    parbreak()
    [We hereby confirm that the submitted manuscript have been developed in accordance with the journal’s instructions and guidelines for authors and applicable international ethical standards of publishing, the principles of which are familiar to me.]
    parbreak()
    [The manuscript is not burdened by any obligations to other entities or natural persons and authors are not authorized to publish, use or disseminate the manuscript to other entity. All copyright material (e.g. tables, figures or extensive quotations) included to paper are reproduced with permission of licenses owners.]
    parbreak()
    [At the same time, on behalf of the entire team of authors I declare that I agree with the publishing of the revised version of paper after peer-review and after final proofreading, in standard PDF format with all the necessary publication formalities (heading, page numbers and so on).]
    parbreak()
    strong[Please specify the contributions of the individual co-authors of the article:]
    if named and has(s("author-contributions")){s("author-contributions")}else if named{for a in au{block([#a.name: #line(length:55%)])}}
    parbreak()
    [*Data Availability Statement:* #s(if named{"data-availability"}else{"data-availability-blind"})]
    parbreak()
    [*Conflicts of Interest:* #s(if named{"conflicts"}else{"conflicts-blind"})]
    parbreak()
    if named{block(width:100%,above:15pt,breakable:false,[
      In #if has(g("declaration_place")){g("declaration_place")}else{line(length:28%)} (place) #h(1fr) Date: #if has(g("declaration_date")){g("declaration_date")}else{line(length:22%)}
      #v(20pt)
      Signature of the corresponding author: #line(length:35%)
    ])}
  }
  if mode=="identification"{identification();return}
  if mode=="declaration"{declaration();return}
  if mode=="supplement"{title();section([Supplementary material],"supplement");return}
  title();identity();abstract-block()
  s("body");s("figures");s("tables")
  appendix()
  section([Use of generative AI],if named{"ai-disclosure"}else{"ai-disclosure-blind"})
  section([Data availability],if named{"data-availability"}else{"data-availability-blind"})
  section([Conflicts of interest],if named{"conflicts"}else{"conflicts-blind"})
  refs()
  if mode=="complete"{if named{pagebreak(weak:true);identification();pagebreak(weak:true);declaration()};section([Supplementary material],"supplement")}
  else{
    if named and (has(s("acknowledgements")) or has(s("funding"))){block([Acknowledgements and funding are supplied in the Letter of Identification.])}
    if has(s("supplement")){block([Supplementary material is supplied separately.])}
  }
}

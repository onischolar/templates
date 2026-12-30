#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let a=if meta.is_blind{()}else{meta.authors}
  let part=g("document_part",d:"main")
  let author-run=if meta.is_blind{""}else{if has(g("running_authors")){upper(g("running_authors"))}else{upper(if a.len()>3{a.first().name+" et al."}else{a.map(x=>x.name).join(" AND ")})}}
  let title-run=if has(g("short_title")){g("short_title")}else{meta.title}
  let compact(v)={
    if v.clusters().len()<=64{return v}
    let words=()
    for w in v.split(" "){if (words+(w,)).join(" ").clusters().len()>61{break};words.push(w)}
    words.join(" ")+"…"
  }
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:(left:25.4mm,right:39.6mm,top:35.4mm,bottom:46.6mm),
    header:context{
      let p=counter(page).get().first()
      set text(size:9pt)
      if p==1{align(left,[Journal of Computational Mathematics])}else if calc.even(p){
        grid(columns:(auto,1fr),align:(left,right),gutter:8pt,str(p),text(size:8pt,compact(author-run)))
      }else{
        grid(columns:(1fr,auto),align:(left,right),gutter:8pt,text(size:8pt,compact(title-run)),str(p))
      }
    },header-ascent:35%,footer:context{if counter(page).get().first()==1{align(center,[1])}})
  set text(font:("New Computer Modern","Latin Modern Roman","CMU Serif")+latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:3.2pt,spacing:3.2pt,justify:true,first-line-indent:(amount:15pt,all:false))
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:10pt)
  show heading.where(level:3):set text(size:10pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:10pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[: ])
  show figure.caption:set text(size:9pt)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:3pt,y:3pt),stroke:(_,y)=>if y==0{(top:.5pt,bottom:.5pt)},align:center)
  show table:set text(size:9pt)
  show table.cell:set par(leading:2pt,first-line-indent:0pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  let sec(k,label)=if has(s(k)){heading(numbering:none,outlined:false,label);s(k)}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:9pt,leading:3pt,entry-spacing:3pt,hanging-indent:15pt)
  }
  let environments=("theorem","lemma","corollary","definition","proposition","remark","example","algorithm")
  let sectioned(doc,appendix:false)={
    let section(run)=if run.len()>0{context {
      let h=counter(heading).get().first()
      let num(n)=if h==0{str(n)}else{numbering(if appendix{"A.1"}else{"1.1"},h,n)}
      set math.equation(numbering:n=>[(#num(n))])
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      show figure.where(kind:"theorem"):set figure(numbering:num)
      show figure.where(kind:"lemma"):set figure(numbering:num)
      show figure.where(kind:"corollary"):set figure(numbering:num)
      show figure.where(kind:"definition"):set figure(numbering:num)
      show figure.where(kind:"proposition"):set figure(numbering:num)
      show figure.where(kind:"remark"):set figure(numbering:num)
      show figure.where(kind:"example"):set figure(numbering:num)
      show figure.where(kind:"algorithm"):set figure(numbering:num)
      run.join()
    }}
    let run=()
    for item in doc.fields().at("children",default:(doc,)){
      if item.func()==heading and item.at("depth",default:1)==1 and item.at("outlined",default:true){
        section(run)
        run=()
        counter(math.equation).update(0)
        for k in ("image","table"){counter(figure.where(kind:if k=="image"{image}else{table})).update(0)}
        for k in environments{counter(figure.where(kind:k)).update(0)}
        item
      }else{run.push(item)}
    }
    section(run)
  }
  let front()={
    block(width:100%,above:10mm,below:14pt,sticky:true,align(center,text(size:12pt,weight:"bold",[
      #upper(meta.title)#if not meta.is_blind and has(g("title_note")){footnote(numbering:"*",g("title_note"))}
    ])))
    if a.len()>0{
      for x in a{
        block(width:100%,below:1pt,sticky:true,align(center,text(size:9pt,x.name)))
        let units=x.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
        let address=x.at("address",default:"")
        let values=units+(if has(address) and address not in units{(address,)}else{()})
        if values.len()>0{block(width:100%,below:1pt,align(center,text(size:9pt,style:"italic",values.join("; "))))}
        let extra=(if has(x.at("email",default:"")){[Email: #link("mailto:"+x.email,x.email)]},if has(x.at("orcid",default:"")){[ORCID: #link("https://orcid.org/"+x.orcid,x.orcid)]},if has(x.at("present_address",default:"")){[Present address: #x.present_address]},if has(x.at("note",default:"")){x.note},if x.at("corresponding",default:false){[Corresponding author]}).filter(has)
        if extra.len()>0{block(width:100%,below:4pt,align(center,text(size:9pt,style:"italic",extra.join("; "))))}
      }
    }
    if not meta.is_blind {
      if has(g("correspondence")){block(width:100%,below:5pt,align(center,text(size:9pt,g("correspondence"))))}
      if has(s("contact-details")){block(width:100%,below:5pt,align(center,text(size:9pt,s("contact-details"))))}
    }
    counter(footnote).update(0)
  }
  if part=="supplement"{
    front();sec("supplementary",[Supplementary material]);bib();return
  }
  front()
  if has(s("abstract")) or has(g("msc")) or meta.keywords_list.len()>0{
    block(width:100%,inset:(x:8.8mm),above:7pt,below:10pt,{
      set text(size:9pt)
      set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
      if has(s("abstract")){
        block(sticky:true,below:4pt,align(center,strong([Abstract])))
        s("abstract")
        parbreak()
      }
      if has(g("msc")){[#emph[Mathematics subject classification:] #g("msc")];parbreak()}
      if meta.keywords_list.len()>0{[#emph[Key words:] #meta.keywords_list.join(", ")]}
    })
  }
  if has(s("body")){sectioned(s("body"))}
  if has(s("appendix")){
    let ap=s("appendix")
    counter(heading).update(0)
    counter(math.equation).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first()).]}else{numbering("A.1.",..n.pos())},supplement:[Appendix])
    if not ap.fields().at("children",default:(ap,)).any(x=>x.func()==heading and x.depth==1){heading(numbering:none)[Appendix]}
    sectioned(ap,appendix:true)
  }
  if not meta.is_blind{
    if has(s("acknowledgements")){block(above:10pt,[#strong[Acknowledgments.] #s("acknowledgements")])}
    sec("funding",[Funding])
    sec("author-contributions",[Author contributions])
  }
  sec(if meta.is_blind{"competing-interests-blind"}else{"competing-interests"},[Competing interests])
  sec(if meta.is_blind{"data-availability-blind"}else{"data-availability"},[Data availability])
  sec(if meta.is_blind{"ai-declaration-blind"}else{"ai-declaration"},[AI use disclosure])
  bib()
  if has(s("supplementary")){if part=="complete"{pagebreak(weak:true);sec("supplementary",[Supplementary material])}else{[Supplementary material is supplied separately.]}}
}

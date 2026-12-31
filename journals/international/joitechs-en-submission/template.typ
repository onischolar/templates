#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(x)=x not in (none,"",[],[ ])
  let idn=g("manuscript_language")=="id"
  let tr(e,i)=if idn{i}else{e}
  let output=g("output")
  let note=not meta.is_blind and output!="manuscript" and meta.authors.len()>0
  let paper=output!="metadata" or not note
  let people=if note{meta.authors}else{()}
  let corr=g("corresponding_author")
  let aff(u)={
    let e=u.at("name_en",default:"")
    if not idn and ok(e){e}else{u.name}
  }
  let units=people.map(a=>a.affiliation_list.map(aff)).flatten().filter(ok).dedup()
  let margins=(top:113.75pt,left:113.75pt,bottom:84.95pt,right:84.95pt)
  set document(title:meta.title,author:if paper{()}else{people.map(a=>a.name)})
  set text(font:latin-serif,size:12pt,lang:tr("en","id"),top-edge:1em,bottom-edge:0pt,fill:black)
  set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:true)
  let row(c,size:12pt,a:left,above:0pt,below:0pt,keep:false,lead:1.8pt,justify:false)=block(width:100%,above:above,below:below,sticky:keep,{
    set text(size:size)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:justify)
    align(a,c)
  })
  let h(c,level:1)=row(strong(if level==1{upper(c)}else{c}),above:if level==1{13.8pt}else{2pt},below:1.8pt,keep:true)
  let heading-caption(c)=block(width:100%,sticky:c.kind==table,{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    align(center,[#c.supplement #c.counter.display(c.numbering) #c.body])
  })
  let layout(doc)={
    set heading(numbering:none)
    show heading:k=>h(k.body,level:k.depth)
    set figure(gap:7pt)
    show figure.where(kind:table):set figure(supplement:tr([Table],[Tabel]),numbering:"1")
    show figure.where(kind:image):set figure(supplement:tr([Figure],[Gambar]),numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set block(breakable:true)
    show figure.caption:heading-caption
    set table(align:left+top,stroke:.5pt,inset:(x:4pt,y:3pt))
    show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    doc
  }
  let title()=row(strong(upper(meta.title)),size:14pt,a:center,below:14pt,keep:true,lead:2.1pt)
  let email(a)={
    let x=g("author_emails").split("\n").map(l=>l.split("|").map(p=>p.replace(regex("^\\s+|\\s+$"),""))).find(l=>l.len()==2 and l.first()==a.name)
    if x==none{a.at("email",default:"")}else{x.last()}
  }
  if note{
    page(paper:"a4",margin:margins,numbering:none,{
      title()
      row(emph(tr([Author metadata for OJS only],[Metadata penulis untuk OJS])),size:10pt,a:center,below:12pt,keep:true)
      row(people.map(a=>{
        let tag=a.affiliation_list.map(aff).filter(ok).dedup().map(u=>str(units.position(v=>v==u)+1)).join(",")+if a.name==corr{"*"}else{""}
        [#strong(a.name)#if ok(tag){super(tag)}]
      }).join([, ]),size:10pt,a:center,lead:1.55pt,below:8pt,keep:units.len()>0)
      for (i,u) in units.enumerate(){row([#super(str(i+1)) #u],a:center,size:10pt,lead:1.55pt,below:1.55pt)}
      for a in people{
        if ok(email(a)){row([#a.name: #email(a)],size:10pt,lead:1.55pt,above:4pt)}
      }
      if ok(corr){row([*#tr([Corresponding author],[Korespondensi]):* #corr],size:10pt,above:6pt)}
      if ok(g("funding")){h(tr([Funding],[Pendanaan]));g("funding")}
      if ok(g("conflicts")){h(tr([Conflict of Interest],[Konflik Kepentingan]));g("conflicts")}
      if ok(s("acknowledgements")){h(tr([Acknowledgements],[Ucapan Terima Kasih]));s("acknowledgements")}
    })
  }
  if paper{
    page(paper:"a4",margin:margins,numbering:none,{
      title()
      let summary(label,val,key,kw,lang)={
        if ok(val) or ok(kw){
          set text(lang:lang)
          if ok(val){
            row(strong(label),size:10pt,above:9pt,below:1.55pt,lead:1.55pt,keep:true)
            row(val,size:10pt,below:1.55pt,lead:1.55pt,justify:true)
          }
          if ok(kw){row([#strong(key) #kw],size:10pt,below:1.55pt,lead:1.55pt)}
        }
      }
      summary([ABSTRAK],g("abstract_id"),[Kata kunci:],g("keywords_id"),"id")
      summary([ABSTRACT],s("abstract"),[Keywords:],meta.keywords_list.join(", "),"en")
      if ok(s("body")){layout(s("body"))}
      if ok(s("tables")){layout(s("tables"))}
      if ok(g("conflicts_review")){h(tr([Conflict of Interest],[Konflik Kepentingan]));g("conflicts_review")}
      if ok(g("ai_disclosure")){h(tr([AI Disclosure],[Pengungkapan AI]));g("ai_disclosure")}
      if slots.at("bibliography",default:none) not in (none,[],[ ]){
        h(tr([References],[Daftar Pustaka]))
        render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:28.5pt,entry-spacing:1.8pt)
      }
      if ok(s("appendix")){h(tr([Appendix],[Lampiran]));layout(s("appendix"))}
    })
  }
}

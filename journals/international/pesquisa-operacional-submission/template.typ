#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",binding:left,margin:(inside:32mm,outside:29mm,top:33mm,bottom:25mm),numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,lang:"en",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.65pt,spacing:6.65pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:10pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:1.65pt,spacing:1.65pt,first-line-indent:0pt)
  let nc=counter("pope-note")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:n=>context{
    nc.step()
    context{
      let i=nc.get().first()
      [#metadata((index:i,body:n.body))<pope-note-record>#if mode=="complete"{link(label("pope-note-"+str(i)),super(str(i)))}else{super(str(i))} #text(size:9pt,style:"italic")[Footnote not accepted; see Notes proof.]]
    }
  }
  let notes()=context{
    let nn=query(<pope-note-record>).map(x=>x.value)
    if nn.len()>0 or has(s("notes")){
      heading(numbering:none)[Notes (author proof; footnotes are not accepted)]
      for n in nn{block(width:100%)[#metadata(none)#label("pope-note-"+str(n.index)) #super(str(n.index)) #n.body]}
      s("notes")
    }
  }
  let section(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let authors-block(contributions:true)=if named{
    block(width:100%,align(center,text(size:12pt,weight:"bold",[
      #for (i,a) in authors.enumerate(){
        if i>0{[, ]}
        a.name
        super(str(i+1)+if a.at("corresponding",default:false){"*"}else{""})
      }
    ])))
    for (i,a) in authors.enumerate(){
      if a.affiliation_list.len()>0 or has(a.at("email",default:"")) or has(a.at("orcid",default:"")){
        block(width:100%,align(center,[
          #super(str(i+1))#a.affiliation_list.map(u=>u.name).filter(has).join("; ")
          #if has(a.at("email",default:"")){[#text(" / ")#a.email]}
          #if has(a.at("orcid",default:"")){[#text(" / ")#a.orcid]}
        ]))
      }
    }
    if authors.any(a=>a.at("corresponding",default:false)){block(width:100%,align(center,text("*Corresponding author")))}
    if contributions{s("author-contributions")}
  }
  let cover()={
    heading(numbering:none)[Submission letter]
    block(width:100%,strong(meta.title))
    authors-block(contributions:false)
    if named{
      if has(g("correspondence_address")){block(width:100%)[Address: #g("correspondence_address")]}
      if has(g("correspondence_phone")){block(width:100%)[Telephone: #g("correspondence_phone")]}
      s("cover-letter")
    }
  }
  if mode=="cover"{cover();return}
  if mode=="notes"{
    place(top+left,pdf.artifact(hide({s("body");s("appendix");s("tables");s("figures")})))
    context{
      if query(<pope-note-record>).len()==0 and not has(s("notes")){
        heading(numbering:none)[Notes proof]
        [No notes were supplied.]
      }else{notes()}
    }
    return
  }
  block(width:100%,align(center,text(size:12pt,weight:"bold",upper(meta.title))))
  authors-block()
  if has(s("abstract")){
    block(width:100%,[#strong[ABSTRACT.] #text(size:10pt,s("abstract"))])
  }
  if meta.keywords_list.len()>0{block(width:100%)[#strong[Keywords:] #meta.keywords_list.join("; ")]}
  s("body");s("tables");s("figures")
  if has(s("appendix")){
    counter(heading).update(0)
    {set heading(numbering:"A.1",supplement:[Appendix]);s("appendix")}
  }
  if named{
    section("acknowledgements",[Acknowledgments])
    section("funding",[Funding])
    section("competing-interests",[Conflict of interest])
  }else{section("anonymous-competing-interests",[Conflict of interest])}
  section(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  if has(s("body")) or has(s("ai-use")){
    heading(numbering:none)[Use of generative artificial intelligence]
    if has(s("ai-use")){s("ai-use")}else{[Statement not provided.]}
  }
  section("supplementary",[Supplementary material])
  if mode=="complete"{notes();if named and has(s("cover-letter")){cover()}}
  else if named and has(s("cover-letter")){block(width:100%,text(style:"italic")[Submission letter is in the separate Submission letter export.])}
  if has(s("bibliography")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:6.65pt)
  }
}

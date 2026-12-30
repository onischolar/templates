#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let a=if meta.is_blind{()}else{meta.authors}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let part=g("document_part",d:"main")
  let run=if has(g("running_authors")) and not meta.is_blind{g("running_authors")}else{if a.len()>3{a.first().name+" et al."}else{a.map(x=>x.name).join(", ")}}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:(inside:33.4mm,outside:26.6mm,top:37mm,bottom:60mm),header:context {
    let p=counter(page).get().first()
    set text(size:9pt)
    if p==1{align(left,[Commun. Comput. Phys.])}else{
      let center-label=if has(run){[#run / Commun. Comput. Phys.]}else{[Commun. Comput. Phys.]}
      if calc.odd(p){grid(columns:(1fr,auto),gutter:8pt,center-label,str(p))}else{grid(columns:(auto,1fr),gutter:8pt,align:(left,right),str(p),center-label)}
    }
  },header-ascent:40%,footer:context {if counter(page).get().first()==1{align(center,text(size:9pt)[1])}})
  set text(font:("Palatino Linotype","Palatino","TeX Gyre Pagella","P052")+latin-serif,size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:2.6pt,spacing:2.6pt,justify:true,first-line-indent:(amount:15pt,all:false))
  set heading(numbering:"1.1")
  show heading:set text(size:14.4pt,weight:"bold")
  show heading:set block(above:18pt,below:8pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:4):set text(size:11pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set text(font:latin-sans,size:9pt)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:4pt,y:3pt),stroke:.4pt,align:center)
  show table:set text(size:10pt)
  show table:set par(leading:2.4pt,first-line-indent:0pt)
  show table: it=>align(center,block(breakable:true,stroke:(left:.4pt,right:.4pt),inset:(x:1.5pt),it))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  show raw.where(block:true):oni-raw-block
  let sec(k,label,required:false)=if required or has(s(k)){heading(numbering:none,outlined:false,label);if has(s(k)){s(k)}}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[#text(size:10pt)[References]]
    render-bib(slots.bibliography,size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:18pt)
  }
  let sek=( "theorem","lemma","corollary","definition","proposition","remark","example")
  let sectioned(doc,appendix:false)={
    let section(run)=if run.len()>0{context{
      let h=counter(heading).get().first()
      let num(n)=if h==0{str(n)}else{numbering(if appendix{"A.1"}else{"1.1"},h,n)}
      set math.equation(numbering:n=>[(#num(n))])
      show figure.where(kind:"theorem"):set figure(numbering:num)
      show figure.where(kind:"lemma"):set figure(numbering:num)
      show figure.where(kind:"corollary"):set figure(numbering:num)
      show figure.where(kind:"definition"):set figure(numbering:num)
      show figure.where(kind:"proposition"):set figure(numbering:num)
      show figure.where(kind:"remark"):set figure(numbering:num)
      show figure.where(kind:"example"):set figure(numbering:num)
      run.join()
    }}
    let run=()
    for item in doc.fields().at("children",default:(doc,)){
      if item.func()==heading and item.at("depth",default:1)==1 and item.at("outlined",default:true){
        section(run)
        run=()
        counter(math.equation).update(0)
        for k in sek{counter(figure.where(kind:k)).update(0)}
        item
      }else{run.push(item)}
    }
    section(run)
  }
  let title()=block(above:18mm,below:11pt,sticky:true,text(size:14.4pt,weight:"bold",meta.title))
  if part=="supplement"{
    title();if a.len()>0{a.map(x=>x.name).join(", ");parbreak()}
    sec("supplementary",[Supplementary material])
    bib()
    return
  }
  title()
  if a.len()>0{
    block(width:100%,below:8pt,text(size:12pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}]).join(", ",last:" and ")))
    for (i,u) in orgs.enumerate(){
      block(width:100%,below:3pt,text(size:10pt,style:"italic",[#super(str(i+1)) #u.name]))
    }
    let contacts=a.map(x=>{
      let vals=(if has(x.at("email",default:"")){link("mailto:"+x.email,x.email)},if has(x.at("orcid",default:"")){[ORCID: #link("https://orcid.org/"+x.orcid,x.orcid)]},if has(x.at("address",default:"")) and not units(x).any(u=>x.address in (u.name,u.at("name_en",default:""))){x.address},if has(x.at("present_address",default:"")){[Present address: #x.present_address]},if has(x.at("note",default:"")){x.note}).filter(has)
      if vals.len()>0{[#vals.join([; ]) (#x.name)]}
    }).filter(has)
    if contacts.len()>0{footnote(numbering:n=>if a.any(x=>x.at("corresponding",default:false)){"*"}else{""},[
      #if a.any(x=>x.at("corresponding",default:false)){[Corresponding author: #a.filter(x=>x.at("corresponding",default:false)).map(x=>x.name).join(", "). ]}
      Email and contact details: #contacts.join([; ]).
    ])}
    counter(footnote).update(0)
  }
  if has(s("abstract")){
    block(width:100%,above:16pt,below:8pt,inset:(left:17mm),text(size:10pt,[#strong[Abstract.] #s("abstract")]))
  }
  if has(g("msc")){block(text(size:10pt,[#strong[MSC2020 classifications:] #g("msc")]))}
  if has(g("pacs")){block(text(size:10pt,[#strong[PACS:] #g("pacs")]))}
  if meta.keywords_list.len()>0{block(text(size:10pt,[#strong[Key words:] #meta.keywords_list.join(", ")]))}
  if has(s("body")){sectioned(s("body"))}
  if has(s("appendix")){
    let ap=s("appendix")
    counter(heading).update(0)
    counter(math.equation).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
    if not ap.fields().at("children",default:(ap,)).any(x=>x.func()==heading and x.depth==1){heading(numbering:none)[Appendix]}
    sectioned(ap,appendix:true)
  }
  if not meta.is_blind{sec("acknowledgements",[Acknowledgments])}
  sec(if meta.is_blind{"competing-interests-blind"}else{"competing-interests"},[Competing interests],required:true)
  if not meta.is_blind{sec("funding",[Funding],required:true)}
  sec(if meta.is_blind{"data-availability-blind"}else{"data-availability"},[Data availability])
  sec(if meta.is_blind{"code-availability-blind"}else{"code-availability"},[Code availability])
  sec(if meta.is_blind{"ai-declaration-blind"}else{"ai-declaration"},[Use of AI tools])
  bib()
  if has(s("supplementary")){if part=="complete"{pagebreak(weak:true);sec("supplementary",[Supplementary material])}else{[Supplementary material is supplied separately.]}}
}

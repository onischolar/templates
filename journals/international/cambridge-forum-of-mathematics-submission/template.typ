#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], (), [ ])
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let a = if meta.is_blind { () } else { meta.authors }
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let journal=if g("journal",d:"sigma")=="pi"{"Forum of Mathematics, Pi"}else{"Forum of Mathematics, Sigma"}
  let part=g("document_part",d:"main")
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(width:174mm,height:247mm,margin:(inside:15.6mm,outside:14.4mm,top:20mm,bottom:11.7mm),header:context{
    let p=counter(page).get().first()
    set text(size:10pt)
    if calc.even(p){
      [#p #h(20pt)#if a.len()>0{emph(if a.len()>1{a.first().name+" et al."}else{a.first().name})}]
    }else{
      align(right,[#emph(journal)#h(20pt)#p])
    }
  },header-ascent:40%,footer:none)
  set text(font:latin-serif,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:2pt,justify:true,first-line-indent: (amount:10pt,all:false))
  set heading(numbering:"1.1.")
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading:set block(above:11pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt,style:"italic")
  show figure.caption:set align(center)
  set table(stroke:(x:none,y:.45pt),inset:(x:3pt,y:3pt))
  show table:set text(size:9pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  let sec(k,label)=if has(s(k)){heading(numbering:none,outlined:false,label);s(k)}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:2pt,hanging-indent:14pt)
  }
  let front()={
    block(above:20pt,below:17pt,sticky:true,text(size:8.5pt,weight:"bold")[RESEARCH ARTICLE])
    block(above:8pt,below:10pt,sticky:true,text(size:16pt,weight:"bold",meta.title))
    if a.len()>0{
      block(below:6pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("†")}#if has(x.at("note",default:"")) or has(x.at("present_address",default:"")){footnote(numbering:"*",[#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", ",last:" and "))
      block({
        set text(size:8pt)
        set par(leading:2pt,first-line-indent:0pt)
        for (i,u) in orgs.enumerate(){
          let contacts=a.filter(x=>units(x).any(v=>v.name==u.name) and has(x.at("email",default:"")))
          [#super(str(i+1)) #u.name#if contacts.len()>0{[; E-mail: #contacts.map(x=>link("mailto:"+x.email,x.email)).join("; ")]}]
          parbreak()
        }
        for x in a{
          if x.at("corresponding",default:false){[† Corresponding author: #x.name];parbreak()}
          let addr=x.at("address",default:"")
          if has(addr) and not units(x).any(u=>addr in (u.name,u.at("name_en",default:""))){[#x.name: #addr];parbreak()}
          if units(x).len()==0 and has(x.at("email",default:"")){[#x.name: #link("mailto:"+x.email,x.email)];parbreak()}
          if has(x.at("orcid",default:"")){[#x.name: #link("https://orcid.org/"+x.orcid,x.orcid)];parbreak()}
        }
      })
    }
  }
  if part in ("overview","supplement"){
    block(above:20pt,below:10pt,strong(meta.title))
    if a.len()>0{a.map(x=>x.name).join(", ");parbreak()}
    if part=="overview"{sec("overview",[Overview])}else{sec("supplementary",[Supplementary material])}
    bib()
    return
  }
  front()
  counter(footnote).update(0)
  if meta.keywords_list.len()>0{
    block(above:6pt,below:6pt,text(size:8pt,[#strong[Keywords:] #meta.keywords_list.join(", ")]))
  }
  if has(g("msc_primary")) or has(g("msc_secondary")){
    block(text(size:8pt,[#strong[MSC Codes:] #if has(g("msc_primary")){[#emph[Primary] – #g("msc_primary")]}#if has(g("msc_secondary")){[#if has(g("msc_primary")){[; ]}#emph[Secondary] – #g("msc_secondary")]}]))
  }
  if has(s("abstract")){
    block(above:15pt,below:3pt,sticky:true,text(size:9pt,weight:"bold")[Abstract])
    {
      set text(size:9pt)
      set par(leading:2pt,first-line-indent:0pt)
      s("abstract")
    }
    v(8pt)
  }
  sec("overview",[Overview])
  if g("include_contents",d:false){outline(title:[Contents],depth:3)}
  // Number displayed equations within their source sections, as in the author class.
  let sectioned(doc, appendix:false)={
    let section(run)=if run.len()>0{context {
      let top=counter(heading).get().first()
      set math.equation(numbering:n=>if top==0{[(#n)]}else{[(#numbering(if appendix{"A.1"}else{"1.1"},top,n))]})
      run.join()
    }}
    let run=()
    for item in doc.fields().at("children",default:(doc,)){
      if item.func()==heading and item.at("depth",default:1)==1 and item.at("outlined",default:true){
        section(run)
        run=()
        counter(math.equation).update(0)
        item
      }else{run.push(item)}
    }
    section(run)
  }
  if has(s("body")){sectioned(s("body"))}
  if has(s("appendix")){
    let ap=s("appendix")
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first()).]}else{numbering("A.1.",..n.pos())},supplement:[Appendix])
    if not ap.fields().at("children",default:(ap,)).any(x=>x.func()==heading and x.depth==1){heading(numbering:none)[Appendix]}
    counter(math.equation).update(0)
    sectioned(ap,appendix:true)
  }
  if not meta.is_blind{
    sec("acknowledgements",[Acknowledgements])
    sec("funding",[Funding])
    sec("author-contributions",[Author contributions])
  }
  sec(if meta.is_blind{"competing-interests-blind"}else{"competing-interests"},[Competing interests])
  sec(if meta.is_blind{"data-availability-blind"}else{"data-availability"},[Data availability])
  sec(if meta.is_blind{"ai-declaration-blind"}else{"ai-declaration"},[Declaration of AI use])
  if has(s("supplementary")){
    heading(numbering:none,outlined:false)[Supplementary material]
    if part=="complete"{s("supplementary")}else{[Supplementary material is supplied separately.]}
  }
  bib()
}

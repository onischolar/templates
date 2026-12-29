#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let all=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold")
  show heading:set block(width:100%,above:21.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  set table(align:left+top,inset:5pt)
  show table.cell:set par(leading:5pt,spacing:5pt)
  show figure:set block(above:10pt,below:10pt)
  show footnote.entry:set par(leading:5pt,spacing:5pt)
  let field(title,value)=if has(value){heading(numbering:none,title);value;parbreak()}
  let pair(title,value)=if has(value){[*#title:* #value];parbreak()}
  if has(meta.title){block(width:100%,below:15.6pt,sticky:true,strong(meta.title))}
  if authors.len()>0{
    authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ])
    parbreak()
    for (i,u) in all.enumerate(){[#super(str(i+1)) #u];parbreak()}
    let contact=authors.filter(a=>a.at("corresponding",default:false))
    pair([Correspondence],contact.map(a=>a.name).join(", "))
    pair([Address],g("correspondence_address"))
    let mail=if has(g("correspondence_email")){g("correspondence_email")}else{contact.at(0,default:(:)).at("email",default:"")}
    pair([Email],mail)
  }
  field([Abstract],s("abstract"))
  if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  // A named section and a body heading can both be supplied. Keep the original heading, labels and both paragraphs.
  let sec-names=(introduction:("introduction","background"),methods:("methods","method","materials and methods"),results:("results","result"),discussion:("discussion","conclusion","conclusions"))
  let body=s("body")
  let nodes=if has(body){body.at("children",default:(body,))}else{()}
  let key(h)=sec-names.keys().find(k=>lower(h.body.at("text",default:"")) in sec-names.at(k))
  let body-has(k)=nodes.any(n=>n.func()==heading and n.depth==1 and key(n)==k)
  let section(k,title)=if has(s(k)) and not body-has(k){field(title,s(k))}
  section("introduction",[Introduction])
  section("methods",[Methods])
  section("results",[Results])
  if has(body){
    show heading.where(level:1):h=>context {
      h
      let k=key(h)
      if k!=none and has(s(k)){
        let used=counter("merged-"+k)
        if used.get().first()==0{used.step();s(k);parbreak()}
      }
    }
    body
    parbreak()
  }
  section("discussion",[Discussion])
  if named{field([Acknowledgements],s("acknowledgements"))}
  field([Funding],s(if named{"funding"}else{"funding-blind"}))
  field([Competing interests],s(if named{"competing-interests"}else{"competing-interests-blind"}))
  if named{field([Author contributions],s("author-contributions"))}
  field([Data availability],s(if named{"data-availability"}else{"data-availability-blind"}))
  s("tables")
  s("figures")
  field([Figure legends],s("figure-legends"))
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:n=>[Appendix #numbering("A",n)])
    s("appendix")
  }
  field([Supplementary information],s("supplementary"))
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
    else{s("bib_manual")}
  }
}

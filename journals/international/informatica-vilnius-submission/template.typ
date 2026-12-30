#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let roman=("TeX Gyre Termes",)+latin-serif
  let aff(u)=u.at("affiliation_list",default:()).map(x=>if has(x.at("name_en",default:"")){x.name_en}else{x.name}).filter(has).dedup()
  let units=a.map(aff).flatten().dedup()
  let title=meta.title
  let short=if has(g("short_title")){g("short_title")}else{title}
  let auth=if named and has(g("short_author")){g("short_author")}else if a.len()==1{a.first().name}else if a.len()>1{a.first().name+" et al."}else{""}
  set document(title:title,author:a.map(x=>x.name))
  set page(width:170mm,height:240mm,margin:(inside:20mm,outside:25.6mm,top:21.5mm,bottom:23.5mm),header:context{
    let p=counter(page).get().first()
    set text(font:roman,size:9pt)
    if p==1{align(right,str(p))}
    else if calc.even(p){grid(columns:(auto,1fr),align:(left,center),str(p),emph(auth))}
    else{grid(columns:(1fr,auto),align:(center,right),emph(short),str(p))}
  },header-ascent:25%)
  set text(font:roman,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:3pt,spacing:2pt,first-line-indent:(amount:1em,all:false))
  set heading(numbering:(..n)=>if n.pos().len()<=3{numbering("1.1.",..n)}else{none})
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading:set block(above:9pt,below:6pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set align(left)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(leading:2pt,spacing:0pt)
  set figure(gap:11pt,numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top,separator:linebreak())
  show figure.where(kind:table):set figure(gap:4pt)
  show figure.caption:set text(size:8pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt)
  set table(stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none},inset:(x:3pt,y:3pt))
  show table:set text(size:8pt)
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:0pt)}else{s("bib_manual")}
  }
  let sup=(s("supplementary"),s("supplement")).filter(has).join([#parbreak()])
  let front()={
    v(24pt)
    block(below:18pt,sticky:true,{
      set par(justify:false,first-line-indent:0pt,leading:5pt)
      text(size:17pt,title)
      if named and has(s("title-note")){footnote(numbering:n=>"",s("title-note"))}
    })
    if a.len()>0{
      block(below:8pt,{
        set par(first-line-indent:0pt,justify:false,leading:2pt)
        text(size:12pt,a.map(u=>{
          let ids=aff(u).map(p=>str(units.position(x=>x==p)+1))
          [#u.name#if ids.len()>0{super(ids.join(","))}#if u.at("corresponding",default:false){super("*")}]
        }).join(", "))
        for (i,u) in units.enumerate(){parbreak();text(size:9pt,style:"italic",[#super(str(i+1))#h(.3em)#u])}
        for u in a{
          let email=u.at("email",default:"")
          if has(email){parbreak();text(size:9pt,style:"italic",[e-mail: #email])}
          for (k,label) in (("address","Postal address"),("present_address","Current address"),("orcid","ORCID"),("note","Author note")){
            let v=u.at(k,default:"")
            if has(v) and v not in aff(u){parbreak();text(size:9pt,[#u.name — #label: #v])}
          }
        }
        if a.any(u=>u.at("corresponding",default:false)){parbreak();text(size:9pt,"* Corresponding author.")}
        if has(s("author-note")){parbreak();s("author-note")}
        if has(s("present-address")){parbreak();s("present-address")}
      })
    }
    if named and has(s("dedication")){block(inset:(left:14pt),emph(s("dedication")));parbreak()}
    counter(footnote).update(0)
    if has(s("abstract")) or meta.keywords_list.len()>0{
      block(above:12pt,below:16pt,{
        set text(size:9pt)
        set par(first-line-indent:0pt,leading:2pt,spacing:6pt)
        if has(s("abstract")){[#strong[Abstract.] #s("abstract")];parbreak()}
        if meta.keywords_list.len()>0{[#strong[Key words:] #meta.keywords_list.join(", ").]}
      })
    }
  }
  if mode=="supplement"{
    heading(numbering:none)[Supplementary Material]
    text(size:14pt,title);parbreak()
    if named and a.len()>0{a.map(u=>u.name).join(", ");parbreak()}
    if has(sup){sup}
    refs()
    return
  }
  front()
  s("body")
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,above:9pt,below:6pt,sticky:true,strong([Appendix #numbering("A",counter(heading).get().first()). #h.body]))
    if not s("appendix").at("children",default:(s("appendix"),)).any(n=>n.func()==heading and n.depth==1){heading[Appendix]}
    s("appendix")
  }
  if named{
    section("acknowledgements","Acknowledgments")
    section("funding","Funding")
    section("author-contributions","Author contributions")
  }
  section(if named{"competing-interests"}else{"competing-interests-blind"},"Competing interests")
  section(if named{"ai-declaration"}else{"ai-declaration-blind"},"Statement on AI use")
  section("supplementary-material","Supplementary material")
  if has(sup){if mode=="complete"{heading(numbering:none)[Supplementary material];sup}else{[Supplementary material is supplied separately.];parbreak()}}
  refs()
  if has(g("submission_date")){block(above:12pt,below:8pt,emph([Received: #g("submission_date")]))}
  if named and has(s("author-biography")){block(above:12pt,s("author-biography"))}
}

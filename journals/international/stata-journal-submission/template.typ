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
  let roman=("Latin Modern Roman",)+latin-serif
  let sans=("Latin Modern Sans",)+latin-sans
  let aff(u)=u.at("affiliation_list",default:()).map(x=>if has(x.at("name_en",default:"")){x.name_en}else{x.name}).filter(has).dedup()
  let units=a.map(aff).flatten().dedup()
  let title=meta.title
  let short=if has(g("short_title")){g("short_title")}else{title}
  let auth=if named and has(g("short_author")){g("short_author")}else if a.len()==1{a.first().name}else if a.len()>1{a.first().name+" et al."}else{""}
  set document(title:title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:(x:117pt,top:47mm,bottom:37mm),header:context{
    let p=counter(page).get().first()
    set text(font:roman,size:9pt)
    if p==1{grid(columns:(1fr,auto),align:(left,right),[The Stata Journal],str(p))}
    else if calc.even(p){grid(columns:(auto,1fr),align:(left,right),str(p),strong(emph(short)))}
    else{grid(columns:(1fr,auto),align:(left,right),strong(emph(auth)),str(p))}
  },header-ascent:25%)
  set text(font:roman,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:(amount:15pt,all:false))
  set heading(numbering:(..n)=>if n.pos().len()<=3{numbering("1.1",..n)}else{none})
  show heading:set text(font:sans,size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:14.4pt)
  show heading.where(level:2):set text(size:12pt)
  show heading:set block(above:15pt,below:8pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt)
  // Only cited display equations receive a number (SJ submission guidelines).
  set math.equation(number-align:right,numbering:n=>context{
    let locs=query(ref).filter(r=>r.element!=none and r.element.func()==math.equation).map(r=>r.element.location()).dedup()
    let all=query(math.equation.where(block:true))
    let wanted=all.filter(e=>e.location() in locs)
    let here=all.at(n - 1,default:none)
    if here!=none and here.location() in locs{numbering("(1)",wanted.position(e=>e.location()==here.location())+1)}
  })
  
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(leading:2pt,spacing:0pt)
  set figure(gap:11pt,numbering:"1")
  
  show figure.where(kind:table):set figure.caption(position:top,separator:[: ])
  show figure.where(kind:table):set figure(gap:4pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt)
  set table(stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none},inset:(x:3pt,y:3pt))
  show table:set text(size:10pt)
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:8pt,hanging-indent:10pt)}else{s("bib_manual")}
  }
  let sup=(s("supplementary"),s("supplement")).filter(has).join([#parbreak()])
  let front()={
    block(below:16pt,sticky:true,{
      set par(justify:false,first-line-indent:0pt,leading:5pt)
      align(center,text(font:sans,size:17.3pt,weight:"bold",title))
      if named and has(s("title-note")){footnote(numbering:n=>"",s("title-note"))}
    })
    if a.len()>0{
      block(below:10pt,{
        set par(first-line-indent:0pt,justify:false,leading:2pt)
        let cards=a.map(u=>align(center,block(width:100%,{
          text(size:10pt,u.name)
          for p in aff(u){parbreak();text(size:10pt,p)}
          for (k,label) in (("email",""),("address",""),("present_address","Current address"),("orcid","ORCID"),("note","Author note")){
            let v=u.at(k,default:"")
            if has(v) and v not in aff(u){parbreak();text(size:10pt,if label==""{v}else{[#label: #v]})}
          }
          if u.at("corresponding",default:false){parbreak();text(size:9pt)[Corresponding author]}
        })))
        grid(columns:(1fr,1fr),gutter:10pt,..cards)
        if has(s("author-note")){parbreak();s("author-note")}
        if has(s("present-address")){parbreak();s("present-address")}
      })
    }
    if named and has(s("dedication")){block(inset:(left:14pt),emph(s("dedication")));parbreak()}
    counter(footnote).update(0)
    if has(s("abstract")) or meta.keywords_list.len()>0 or has(g("article_tag")){
      block(inset:(x:25pt),above:12pt,below:16pt,{
        set text(size:9pt)
        set par(first-line-indent:0pt,leading:2pt,spacing:6pt)
        if has(s("abstract")){[#text(font:sans,weight:"bold")[Abstract.] #s("abstract")];parbreak()}
        if meta.keywords_list.len()>0 or has(g("article_tag")){[#text(font:sans,weight:"bold")[Keywords:] #((g("article_tag"),..meta.keywords_list).filter(has).join(", "))]}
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
  if mode=="cover"{heading(numbering:none)[Cover letter];text(size:14pt,title);parbreak();if named{a.map(u=>[#u.name #u.at("email",default:"")]).join([; ]);parbreak();s("cover-letter")};return}
  front()
  s("body")
  if has(s("conclusion")){heading[Conclusions];s("conclusion");parbreak()}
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
  if named and has(s("author-biography")){block(above:12pt,text(font:sans,size:9pt,weight:"bold")[About the authors]);text(size:9pt,s("author-biography"))}
  if named and has(s("cover-letter")){if mode=="complete"{pagebreak(weak:true);heading(numbering:none)[Cover letter];s("cover-letter")}else{block(above:8pt,[Cover letter is supplied separately.])}}
}

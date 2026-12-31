#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:))={
  let slots = if meta.is_blind {slots + ("ai_declaration": slots.at("ai_declaration-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(x)=x not in ("",none,[])
  let mode = meta.at("output",default:"preview")
  let named = not meta.is_blind and true
  let authors=if named{meta.authors}else{()}
  let blue=rgb("#246597")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:latin-serif,lang:"en",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:1.8pt,spacing:12pt,first-line-indent:0pt,justify:true)
  let row(c,n:12pt,above:0pt,below:0pt,sticky:false,a:left)=block(width:100%,above:above,below:below,sticky:sticky,{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    align(a,text(size:n,c))
  })
  let rule(w:100%,dy:0pt)=move(dy:dy,line(length:w,stroke:0.6pt+blue))
  let mast()=block(width:100%,height:57pt,{
    place(top+left,line(length:100%,stroke:0.8pt+blue))
    place(top+left,dy:4.5pt,block(width:200pt,align(center,{
      set text(size:14pt)
      set par(leading:5pt,spacing:5pt,justify:false)
      [Journal of Educational Technology#linebreak()& Online Learning]
    })))
    place(top+right,dx:-1.05pt,dy:6.35pt,image("journal-logo.png",width:164.7pt,alt:"Journal of Educational Technology and Online Learning"))
    place(bottom+left,line(length:100%,stroke:0.65pt+blue))
  })
  let title()=row(meta.title,n:16pt,below:13.3pt,sticky:true)
  let cover-foot()={
    let mail=g("correspondence_email")
    let address=g("correspondence_address")
    if ok(mail) or ok(address){
      rule(w:144pt)
      row([#super("*") Corresponding author. #address],n:9pt,above:2pt,below:1.5pt)
      if ok(mail){row([#h(4pt)e-mail addresses: #mail],n:9pt)}
    }
  }
  if mode!="manuscript" {
    page(paper:"a4",margin:(left:15mm,right:15mm,top:118.3pt,bottom:93pt),
      header-ascent:13.8pt,header:context mast(),{
      title()
      let alpha(i)=numbering("a",i+1)
      let unit(a)=if ok(a.at("name_en",default:"")){a.name_en}else{a.name}
      let corr=g("corresponding_author")
      if authors.len()>0{
        row(authors.enumerate().map(((i,a))=>[#a.name #super(alpha(i)+if a.name==corr{"*"}else{""})]).join([, ]),n:12pt,below:12pt)
      }
      for (i,a) in authors.enumerate(){
        let u=a.affiliation_list.map(unit).filter(ok).dedup().join("; ")
        let match=g("author_orcids").split("\n").map(l=>l.split("|").map(x=>x.replace(regex("^\\s+|\\s+$"),""))).find(p=>p.len()==2 and p.first()==a.name)
        let orcid=if match!=none{match.last()}else{a.at("orcid",default:"")}
        row([#super(alpha(i)) #u#if ok(orcid){[; #orcid]}],n:9pt,below:1.3pt)
      }
      if ok(s("acknowledgements")){
        row(strong([Acknowledgments]),n:9pt,above:22pt,below:1.4pt,sticky:true)
        text(size:9pt,s("acknowledgements"))
      }
      if ok(g("cover_ai")){
        row(strong([Declaration of generative AI and AI-assisted technologies in the writing process]),n:9pt,above:21pt,below:1.4pt,sticky:true)
        row(g("cover_ai"),n:9pt)
      }
      if ok(g("social_media")){
        row(strong([Social Media Handles (Optional)]),n:9pt,above:21pt,below:1.4pt,sticky:true)
        row(g("social_media"),n:9pt)
      }

      if ok(g("correspondence_address")) or ok(g("correspondence_email")) {
        v(1fr)
        cover-foot()
      }
    })
  }
  if mode!="title-page"{
    let main-start=label("jetol-manuscript-start")
    let hm=56.7pt
    page(paper:"a4",margin:(left:15mm,right:15mm,top:hm,bottom:20mm),
      header-ascent:6pt,header:context {
        let pages=query(main-start)
        if pages.len()>0 and here().page()!=pages.first().location().page(){
          row([JETOL],n:8pt,below:4pt)
          rule()
        }
      },footer-descent:7pt,footer:context{
        let pages=query(main-start)
        if pages.len()>0 and here().page()!=pages.first().location().page(){
          row(str(here().page() - pages.first().location().page()+1),n:11pt,a:center)
        }
      },{
      [#metadata(none)#main-start]
      v(-9.2pt)
      mast()
      v(13.8pt)
      title()
      if named and mode=="manuscript"{row(authors.map(a=>a.name).join(", "),n:12pt,below:12pt);for a in authors{row(a.affiliation_list.map(u=>u.name).join("; "),n:9pt,below:1.3pt)}}
      let kw=meta.keywords_list.join(", ")
      let highlights=g("highlights").split("\n").map(l=>l.replace(regex("^\\s+|\\s+$"),"")).filter(ok)
      let info=g("article_type")
      if ok(s("abstract")) or highlights.len()>0 or ok(kw){
        block(width:100%,above:38.2pt,below:10pt,breakable:true,{
          set text(size:10pt)
          set par(leading:1.6pt,spacing:2.4pt,justify:false)
          grid(columns:(198.45pt,1fr),rows:(24.35pt,auto),
            inset:(x:5.5pt,y:6.5pt),align:left+top,
            grid.hline(y:0,stroke:.5pt),
            grid.hline(y:1,stroke:.5pt),
            grid.hline(y:2,stroke:.5pt),
            strong([Highlights]),strong([Abstract]),
            block(width:100%,height:auto,{
              let ls=if highlights.len()>0 {list(tight:true,indent:1pt,body-indent:11pt,..highlights.map(text))}else{[]}
              ls
              context v(calc.max(0pt,123pt - measure(ls,width:187.45pt).height))
              row(strong([Article Info:]),n:10pt,below:1.6pt)
              if ok(info){row(info,n:10pt,below:5pt)}
              if ok(kw){row([#strong[Keywords:] #emph(kw)],n:10pt)}
            }),
            block(width:100%,breakable:true,{
              set par(leading:1.6pt,spacing:1.6pt,justify:true)
              if ok(s("abstract")){s("abstract")}
            }),
          )
        })
      }
      set heading(numbering:"1.1.")
      show heading: hd=>{
        let message=if hd.numbering==none{hd.body}else{[#counter(heading).display(hd.numbering) #hd.body]}
        row(if hd.depth==1 {strong(message)} else {emph(message)},above:12pt,below:1.8pt,sticky:true)
      }
      show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
      show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
      show figure.where(kind:table):set figure.caption(position:top)
      set figure.caption(separator:[. ])
      show figure.caption: c=>if c.kind==table {
        block(width:100%,sticky:true,align(left,{
          row(strong([#c.supplement #c.counter.display(c.numbering).]),n:10pt,below:7.5pt,sticky:true)
          row(c.body,n:10pt)
        }))
      }else{row(strong(c),n:10pt,a:center)}
      show figure.where(kind:image):f=>context{
        let gap=text.size+par.leading
        if f.placement==none{block(above:gap,below:gap,f)}
        else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));f}
      }
      show figure.where(kind:table):set block(breakable:true)
      set table(stroke:(x,y)=>if y==0{(top:.5pt,bottom:.4pt)}else{none},align:left+top,inset:4pt)
      show table.cell:set text(size:10pt)
      show table.cell:set par(first-line-indent:0pt,leading:2pt,justify:false)
      if ok(s("body")){s("body")}
      if ok(s("ai_declaration")){
        heading(level:1,numbering:none)[Declaration of generative AI use]
        s("ai_declaration")
      }
      if (slots.at("bibliography", default: none) not in (none, [], [ ])){
        heading(level:1,numbering:none)[References]
        render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:0.5in,entry-spacing:5.5pt)
      }
      if ok(s("appendix")){heading(level:1,numbering:none)[Appendix];s("appendix")}
    })
  }
}

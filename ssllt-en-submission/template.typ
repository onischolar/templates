#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(x)=x not in ("",none,[])
  let mode=meta.at("output",default:"preview")
  let named=not meta.is_blind and mode!="manuscript"
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:if mode=="title-page"{people.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:2pt,spacing:2pt,justify:false)
  let row(c,a:left,sticky:false)=block(width:100%,above:2pt,below:2pt,sticky:sticky,{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    align(a,c)
  })
  let pairs(k)=g(k).split("\n").map(l=>l.split("|").map(x=>x.replace(regex("^\\s+|\\s+$"),""))).filter(p=>p.len()==2)
  let lookup(k,key,alternative:"")={
    let hit=pairs(k).find(p=>p.first()==key)
    if hit!=none{hit.last()}else{alternative}
  }
  let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
  let folio(base)=context {
    let first=query(base).first().location().page()
    let short=g("running_head")
    grid(columns:(1fr,auto),[ #if ok(short){upper(short)} ],str(here().page()-first+1))
  }
  let cover=<ssllt-cover>
  let main=<ssllt-main>
  if named{
    page(paper:"us-letter",margin:1in,header-ascent:24pt,header:folio(cover),{
      [#metadata(none)#cover]
      v(3*14pt)
      row(strong(meta.title),a:center,sticky:true)
      v(14pt)
      if people.len()>0 {row(people.map(a=>a.name).join(", "),a:center,sticky:true)}
      let units=people.map(a=>a.affiliation_list.map(unit)).flatten().filter(ok).dedup()
      for u in units{row(u,a:center)}
      if people.len()>0 {
        v(14pt)
        row(strong([Author Note]),a:center,sticky:true)
        for a in people{
          let affiliations=a.affiliation_list.map(unit).filter(ok).dedup().join("; ")
          let email=lookup("author_emails",a.name,alternative:a.at("email",default:""))
          let address=lookup("author_addresses",a.name)
          let orcid=lookup("author_orcids",a.name,alternative:a.at("orcid",default:""))
          row(strong(a.name),sticky:true)
          if ok(affiliations){row(affiliations)}
          if ok(orcid){row([ORCID: #orcid])}
          if ok(address){row([Postal address: #address])}
          if ok(email){row([Email: #email])}
          v(9pt)
        }
      }
      if ok(s("biography")){row(strong([Notes on Contributors]),a:center,sticky:true);s("biography")}
    })
  }
  if mode!="title-page" or meta.is_blind{
    page(paper:"us-letter",margin:1in,header-ascent:24pt,header:folio(if mode=="preview" and named{cover}else{main}),{
      [#metadata(none)#main]
      row(strong(meta.title),a:center,sticky:true)
      if ok(s("abstract")){
        row(strong([Abstract]),a:center,sticky:true)
        {set par(first-line-indent:0pt);s("abstract")}
      }
      if meta.at("keywords_list",default:()).len()>0{[ #emph([Keywords:]) #meta.keywords_list.join(", ") ] }
      set heading(numbering:none)
      show heading: hd=>{
        if hd.depth==1{row(strong(hd.body),a:center,sticky:true)}
        else if hd.depth==2{row(strong(hd.body),sticky:true)}
        else if hd.depth==3{row(strong(emph(hd.body)),sticky:true)}
        else {
          let c=if hd.depth==4{strong(hd.body)}else{strong(emph(hd.body))}
          row([#h(0.5in)#c.],sticky:true)
        }
      }
      show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
      show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
      show figure:set figure.caption(position:top)
      show figure.where(kind:image):it=>context{
        let gap=text.size+par.leading
        if it.placement==none{set block(above:gap, below:gap);it}
        else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
      }
      show figure.where(kind:table):set block(breakable:true)
      show figure.caption: c=>block(width:100%,sticky:c.kind==table,{
        set par(first-line-indent:0pt)
        align(left,[#strong([#c.supplement #c.counter.display(c.numbering)])#linebreak()#emph(c.body)])
      })
      set table(stroke:(x,y)=>if y==0{(top:.95pt,bottom:.45pt)}else{none},align:left+top,inset:5pt)
      show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
      let runin(body)={
        if "children" not in body.fields(){return body}
        let parts=body.children
        let buf=[]
        let skip=false
        for (i,part) in parts.enumerate(){
          if skip and part.func()==parbreak{skip=false}
          else if part.func()==heading and part.depth>=4 and parts.slice(i+1,calc.min(i+4,parts.len())).any(x=>x.func()==text){
            let label=if part.depth==4{strong(part.body)}else{strong(emph(part.body))}
            buf += label + [. ]
            skip=true
          } else{buf += part;skip=false}
        }
        buf
      }
      if ok(s("body")){runin(s("body"))}
      if ok(s("bibliography")){
        pagebreak(weak:true)
        heading(level:1)[References]
        render-bib(s("bibliography"),size:12pt,leading:2pt,hanging-indent:.5in,entry-spacing:2pt)
      }
      if ok(s("appendix")){
        pagebreak(weak:true)
        heading(level:1)[Appendix]
        s("appendix")
      }
    })
  }
}

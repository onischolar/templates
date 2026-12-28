#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(x)=x not in ("",none,[])
  let mode=g("output")
  let combined=mode in ("","preview")
  let named=not meta.is_blind and (combined or mode in ("title-page","manuscript"))
  let people=if named{meta.authors}else{()}
  let notes=not meta.is_blind and (ok(s("declaration")) or ok(s("acknowledgements"))) and (combined or mode=="statements")
  set document(title:meta.title,author:people.map(a=>a.name))
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  let double=15.6pt
  let single=1.8pt
  set par(first-line-indent:.5in,leading:double,spacing:double,justify:false)
  let row(c,n:12pt,a:left,sticky:false,above:15.6pt,below:15.6pt)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(size:n)
    set par(first-line-indent:0pt,leading:double,spacing:double,justify:false)
    align(a,c)
  })
  let lookup(k,key,alternative:"")={
    let hit=g(k).split("\n").map(l=>l.split("|").map(x=>x.replace(regex("^\\s+|\\s+$"),""))).find(p=>p.len()==2 and p.first()==key)
    if hit!=none{hit.last()}else{alternative}
  }
  let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
  if named{
    page(paper:"us-letter",margin:1in,{
      row(strong(meta.title),n:14pt,sticky:true)
      for a in people{
        row(strong(a.name),sticky:true)
        let aff=a.affiliation_list.map(unit).filter(ok).dedup().join("; ")
        let email=lookup("author_emails",a.name,alternative:a.at("email",default:""))
        let orcid=lookup("author_orcids",a.name,alternative:a.at("orcid",default:""))
        if ok(aff){row(aff,above:0pt,below:0pt)}
        if ok(email){row(email,above:0pt,below:0pt)}
        if ok(orcid){row([ORCID: #orcid],above:0pt,below:0pt)}
      }
    })
  }
  if combined or mode=="manuscript" or meta.is_blind{
    page(paper:"us-letter",margin:1in,{
      row(strong(meta.title),n:14pt,below:45pt,sticky:true)
      if ok(s("abstract")){
        row(strong([Abstract]),sticky:true)
        {set par(first-line-indent:0pt,leading:single,spacing:single);s("abstract")}
      }
      if meta.at("keywords_list",default:()).len()>0{
        row([#emph([Keywords:]) #meta.keywords_list.join(", ")],above:single)
      }
      set heading(numbering:none)
      show heading: hd=>{
        if hd.depth==1{row(strong(hd.body),a:center,sticky:true)}
        else if hd.depth==2{row(strong(hd.body),sticky:true)}
        else if hd.depth==3{row(emph(hd.body),sticky:true)}
        else{text(weight:"bold",[#hd.body.]); text(weight:"regular")[ ]}
      }
      set footnote.entry(separator:line(length:24%,stroke:.5pt))
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
      show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
      show figure:set figure.caption(position:top)
      show figure.where(kind:image):set align(left)
      show figure.where(kind:image):it=>context {
        let gap=text.size+par.leading
        if it.placement==none {block(above:gap,below:gap,it)}
        else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
      }
      show figure.where(kind:table):set block(breakable:true)
      show figure.caption:c=>block(width:100%,sticky:c.kind==table,{
        set par(first-line-indent:0pt)
        align(left,[#strong([#c.supplement #c.counter.display(c.numbering).]) #c.body])
      })
      set table(stroke:(x,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none},align:left+top,inset:5pt)
      show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
      let format-notes(body)={
        if "children" not in body.fields(){return body}
        let parts=body.children
        let buf=[]
        let skip=false
        let until=0
        for (i,part) in parts.enumerate(){
          if i < until {}
          else if part.func()==emph and part.body==[Note.] and i>=2 and parts.at(i - 2).func()==parbreak {
            let tail=parts.slice(i)
            let next=tail.position(x=>x.func()==parbreak)
            until=i+(if next==none{tail.len()}else{next})
            buf += block(width:100%,above:double,below:single,{
              set par(first-line-indent:0pt,leading:single,spacing:single)
              parts.slice(i,until).join()
            })
            skip=false
          }
          else{buf+=part;skip=false}
        }
        buf
      }
      show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)} else {r}
      if ok(s("body")){oni-run-in-headings(format-notes(s("body")), levels:(4,5))}

      if ok(s("bibliography")){
        pagebreak(weak:true)
        heading(level:1)[References]
        render-bib(s("bibliography"),size:12pt,leading:double,hanging-indent:.5in,entry-spacing:double)
      }
      if ok(s("appendix")){
        pagebreak(weak:true)
        heading(level:1)[Appendix]
        oni-run-in-headings(s("appendix"), levels:(4,5))
      }
    })
  }
  if notes or (not meta.is_blind and mode=="statements"){
    page(paper:"us-letter",margin:1in,{
      row(strong(meta.title),n:14pt,sticky:true)
      row(strong([Author Statements]),sticky:true)
      if notes and ok(s("declaration")){s("declaration")}
      if notes and ok(s("acknowledgements")){row(strong([Acknowledgment]),sticky:true);s("acknowledgements")}
    })
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let reviewers=meta.at("export_part",default:"manuscript")=="reviewers"
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:30mm,numbering:"1")
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set par.line(numbering:"1",numbering-scope:"document") if meta.at("line_numbers",default:"yes")=="yes" and not reviewers
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(width:100%,sticky:true,above:18pt,below:8pt)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:15.6pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,above:6pt,below:6pt,align(left,c))
  set table(align:left+top)
  show table:set text(size:12pt)
  show table:set par(justify:false,first-line-indent:0pt,leading:15.6pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(justify:false,leading:15.6pt)
  if reviewers{
    block(width:100%,below:12pt,align(center,strong([Suggested reviewers])))
    if has(meta.title){[Manuscript: #meta.title];parbreak()}
    s("suggested-reviewers")
  }else{
    block(width:100%,below:12pt,align(center,{
      set par(justify:false,first-line-indent:0pt,leading:8pt)
      text(size:14pt,weight:"bold",hyphenate:false,meta.title)
    }))
    if au.len()>0{
      block(width:100%,below:12pt,{
        set par(justify:false,first-line-indent:0pt,leading:15.6pt)
        au.map(a=>[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}]).join(", ")
        for a in au{
          if has(a.at("affiliation",default:"")){parbreak();[#a.name: #a.affiliation]}
          if has(a.at("email",default:"")){parbreak();a.email}
        }
        if has(s("author-contact")){parbreak();s("author-contact")}
      })
    }else if named and has(s("author-contact")){s("author-contact")}
    if has(s("abstract")){
      block(width:100%,below:6pt, [#strong([Abstract]) #s("abstract")])
    }
    if meta.keywords_list.len()>0{
      block(width:100%,below:6pt,[#strong([Keywords:]) #meta.keywords_list.join(", ")])
    }
    if has(s("introduction")){heading([Introduction]);s("introduction")}
    s("body")
    if has(s("conclusion")){heading([Conclusions]);s("conclusion")}
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1")
      let n(i)=[#numbering("A",counter(heading).get().first())#i]
      show figure.where(kind:image):set figure(numbering:n)
      show figure.where(kind:table):set figure(numbering:n)
      set math.equation(numbering:i=>[(#n(i))])
      show heading.where(level:1):h=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        h
      }
      s("appendix")
    }
    if named and (has(s("acknowledgements")) or has(s("funding"))){
      heading(numbering:none,[Acknowledgements])
      s("acknowledgements")
      s("funding")
    }
    if has(s("bibliography")){
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:8mm)
    }
    if named and has(s("suggested-reviewers")){
      block(width:100%,above:10pt,below:10pt,[Suggested reviewer list is exported separately. Choose Export part: Suggested reviewers.])
    }
  }
}

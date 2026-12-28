#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  set document(title:meta.title,author:authors.map(a=>a.name))

  let face=("Gulim",)+zh-sans
  let headface=("HY중고딕",)+zh-strong
  let presenter=g("presenter_index",d:1)
  let idx(a)=units(a).map(u=>str(orgs.position(x=>x.name==u.name)+1)).join(",")
  let names(en:false)={
    let aa=if en{authors.filter(a=>has(a.at("name_en",default:"")))}else{authors}
    aa.map(a=>{
      let n=authors.position(x=>x.name==a.name)+1
      [#if en{a.name_en}else{a.name}#if has(idx(a)){super(idx(a))}#if n==presenter{super("*")}]
    }).join([, ])
  }
  set page(paper:"a4",margin:(top:35mm,bottom:25mm,left:20mm,right:20mm),numbering:none,columns:2,
    header:context {
      set text(font:face,size:9pt)
      set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
      grid(columns:(1fr,1fr),align:(left,right),gutter:4mm,g("meeting_ko",d:"한국항공우주학회 학술대회 논문집"),g("meeting_en",d:"KSAS Conference"))
    })
  set columns(gutter:10mm)
  set text(font:face,size:9pt,lang:"ko",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:1em,justify:true,leading:3pt,spacing:3pt)
  set heading(numbering:none)
  show heading:set text(font:headface,size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:11pt)
  show heading.where(level:1):set align(center)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  set figure(gap:4pt)
  set figure.caption(separator:[. ])
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:headface,size:9pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set table(inset:3pt)
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  if g("output",d:"paper")=="abstract"{
    set page(columns:1,header:none,margin:(top:25mm,bottom:25mm,left:25mm,right:25mm))
    align(center,text(size:12pt,weight:"bold",meta.title))
    v(8pt)
    if has(s("abstract")){s("abstract")}
  }else{
    place(top,scope:"parent",float:true,{
      set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
      align(center,{
        text(font:headface,size:12pt,weight:"bold",meta.title)
        if authors.len()>0{
          v(5pt)
          text(size:10pt,names())
          if orgs.len()>0{parbreak();text(size:10pt,orgs.enumerate().map(((j,u))=>[#u.name#super(str(j+1))]).join([, ]))}
        }
        if has(g("title_en")){v(6pt);text(font:("Arial",)+latin-sans,size:12pt,weight:"bold",g("title_en"))}
        if authors.any(a=>has(a.at("name_en",default:""))){parbreak();text(size:10pt,names(en:true))}
      })
      v(5pt)
      line(length:100%,stroke:1.2pt)
      if meta.keywords_list.len()>0 or meta.keywords_en_list.len()>0{
        v(3pt)
        let key=if meta.keywords_en_list.len()>0{meta.keywords_en_list}else{meta.keywords_list}
        [*Key Words:* #key.join(", ")]
        parbreak()
      }
      v(8pt)
    })
    if has(s("abstract")){block(above:6pt,text(style:"italic",if meta.lang.starts-with("en"){[Abstract not included in the conference paper. Select Online abstract to export it separately.]}else{[초록은 학술대회 논문에 포함되지 않습니다. 온라인 초록을 선택하여 별도로 내보내십시오.]}))}
    slots.body
    if named and has(s("acknowledgements")){heading(numbering:none)[후 기];s("acknowledgements")}
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[참고문헌]
      if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:3pt,entry-spacing:3pt)}
      else if has(s("bib_manual")){render-bib(s("bib_manual"),size:9pt,leading:3pt,entry-spacing:3pt)}
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[부록])
      s("appendix")
    }
  }
}


#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))

  let english=g("paper_language",d:"ko")=="en"
  let face=if english{latin-serif}else{zh-serif}
  let presenter=g("presenter_index",d:1)
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let eauthor=authors.filter(a=>has(a.at("name_en",default:"")))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let indices(a)=units(a).map(u=>str(orgs.position(x=>x.name==u.name)+1)).join(",")
  let titleen=g("title_en")
  let ab=if english and has(s("abstract-en")){s("abstract-en")}else{s("abstract")}
  set page(paper:"a4",margin:(top:30mm,bottom:20mm,left:10mm,right:10mm),columns:2,numbering:none)
  set columns(gutter:12.7mm)
  set text(font:face,size:10pt,lang:if english{"en"}else{"ko"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:1em,justify:true,leading:4pt,spacing:4pt)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n)}else{numbering("1.1",..n)})
  show heading:set text(font:if english{latin-serif}else{zh-strong},size:10pt,weight:"bold")
  show heading:set block(above:9pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  set figure(gap:4pt)
  set figure.caption(separator:[ ])
  show figure:set block(above:5pt,below:5pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[표]})
  show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[그림]})
  show table:set text(size:9pt)
  set table(inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  let names(en:false)={
    let aa=if en{eauthor}else{authors}
    aa.map(a=>[#if en{a.name_en}else{a.name}#if authors.position(x=>x.name==a.name)+1==presenter{[O]}#if orgs.len()>1 and has(indices(a)){super(indices(a))}]).join([, ])
  }
  place(top,scope:"parent",float:true,{
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    align(center,{
      text(font:if english{latin-serif}else{zh-strong},size:16pt,weight:"bold",meta.title)
      if authors.len()>0{
        v(6pt)
        names()
        if orgs.len()>0{
          for (j,u) in orgs.enumerate(){
            parbreak()
            if orgs.len()>1{super(str(j+1))}
            u.name
          }
        }
        let mails=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
        if mails.len()>0{parbreak();mails.join(", ")}
      }
      if not english and has(titleen){v(8pt);text(font:latin-serif,size:14pt,weight:"bold",titleen)}
      if not english and eauthor.len()>0{
        v(4pt);text(font:latin-serif,names(en:true))
        for (j,u) in orgs.enumerate(){
          if has(u.at("name_en",default:"")){
            parbreak()
            if orgs.len()>1{super(str(j+1))}
            text(font:latin-serif,u.name_en)
          }
        }
      }
      if has(ab){v(12pt);strong(if english{[Abstract]}else{[요 약]})}
    })
    if has(ab){
      v(4pt)
      block(width:100%,inset:(left:15mm,right:15mm),{
        set par(first-line-indent:1em,justify:true,leading:5pt,spacing:5pt)
        ab
      })
    }
    v(14pt)
  })
  if named and has(s("acknowledgements")){footnote(s("acknowledgements"))}
  slots.body
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,if english{[References]}else{[참고문헌]})
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:3pt,entry-spacing:3pt)}
    else if has(s("bib_manual")){render-bib(s("bib_manual"),size:10pt,leading:3pt,entry-spacing:3pt)}
  }
  if has(g("demo_url")){parbreak();link(g("demo_url"))}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:if english{[Appendix]}else{[부록]})
    s("appendix")
  }
  if not english and has(s("abstract-en")) {
    block(width:100%,text(style:"italic",if meta.at("lang_code",default:"ko")=="ko" {"영문 초록은 영문 논문에서 사용됩니다. 논문 언어에서 ‘English’를 선택하여 출력하세요."} else if meta.at("lang",default:"ko-KR")=="zh-TW" {"英文摘要欄用於英文稿件；請將稿件語言切換為「英文」後匯出。"} else if meta.at("lang_code",default:"ko")=="zh" {"英文摘要栏用于英文稿件；请将稿件语言切换为“英文”后导出。"} else {"The English abstract field is used in English papers. Select “English” to export it."}))
  }
}


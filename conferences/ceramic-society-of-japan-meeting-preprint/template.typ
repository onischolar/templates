#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let oni-export-notice(en, zh, tw) = {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    text(style:"italic",if lang in ("zh-TW","zh-HK","zh-Hant"){tw}else if code=="zh"{zh}else if code=="ja"{"英文要旨欄を使用しています。もう一方の要旨は原稿内に残っています。"}else{en})
  }
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind {()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let presenter=g("presenter_index",d:1)
  let org(a,english:false)=units(a).map(u=>if english {u.at("name_en",default:"")}else{u.name}).filter(has).join(", ")
  let person(a,english:false)=if english {a.at("name_en",default:"")}else{a.name}
  let en-authors=authors.filter(a=>has(person(a,english:true)))
  let ab=if has(s("abstract-en")){s("abstract-en")}else{s("abstract")}
  set document(title:meta.title,author:authors.map(a=>a.name))

  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:20mm,right:20mm),numbering:none)
  set text(font:latin-text+cjk-faces.ja.serif,size:10pt,lang:"ja",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:true),leading:4pt,spacing:4pt,justify:true)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1)",..n)}else{numbering("1.1",..n)})
  show heading:set text(font:latin-text+cjk-faces.ja.sans,size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:8pt,below:4pt,sticky:true)

  set figure(gap:4pt)
  set figure.caption(separator:[: ])
  show figure:set block(above:5pt,below:5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set table(inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)

  let supervisors=g("supervisor_indices").split(",")
  let byline={
    let groups=authors.map(a=>org(a)).dedup()
    groups.map(o=>{
      let aa=authors.filter(a=>org(a)==o)
      let nn=aa.map(a=>{
        let n=authors.position(x=>x.name==a.name)+1
        [#if n==presenter{[○]}#a.name#if str(n) in supervisors{text("*")}]
      }).join([・])
      [#if has(o){[（#o）]}#nn]
    }).join([，])
  }
  let e-byline=en-authors.map(a=>{
    let n=authors.position(x=>x.name==a.name)+1
    [#if n==presenter {underline(person(a,english:true))}else{person(a,english:true)}#if str(n) in supervisors{text("*")}#if has(org(a,english:true)){[ (#org(a,english:true))]}]
  }).join([, ])
  let contact=if meta.is_blind {""}else{g("contact")}
  if not has(contact){
    contact=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))).map(a=>a.email).join(", ")
  }
  {
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    align(center,{
      v(14pt)
      text(size:12pt,weight:"bold",meta.title)
      if authors.len()>0{v(14pt);byline}
    })
    if has(g("title_en")) or en-authors.len()>0 or has(ab){
      v(14pt)
      set text(font:latin-serif,size:9pt)
      let parts=()
      if has(g("title_en")){parts.push(g("title_en"))}
      if en-authors.len()>0{parts.push(e-byline)}
      if has(ab){parts.push(ab)}
      parts.join(" / ")
    }
    if has(contact){v(5pt);[問合先: #contact]}
    v(10pt)
    line(length:100%,stroke:0.5pt)
    v(7pt)
  }

  slots.body
  if has(s("acknowledgements")){heading(numbering:none)[謝辞];s("acknowledgements")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[参考文献]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:10pt,leading:3pt,entry-spacing:3pt)}
    else if has(s("bib_manual")) {render-bib(s("bib_manual"),size:10pt,leading:3pt,entry-spacing:3pt)}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[付録])
    s("appendix")
  }
  if s("abstract") not in (none,[],[ ],"") and s("abstract-en") not in (none,[],[ ],"") and s("abstract")!=s("abstract-en") {block(width:100%,oni-export-notice("The English abstract field is used. The other abstract remains in the manuscript.","当前使用英文摘要栏；另一摘要仍保留在原稿。","目前使用英文摘要欄；另一摘要仍保留在原稿。"))}
}


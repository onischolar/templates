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

  let english=g("paper_language",d:"ja")=="en"
  let face=if english{("Century",)+latin-serif}else{("MS Mincho",)+zh-serif}
  let headface=if english{("Times New Roman",)+latin-serif}else{("MS Gothic",)+zh-strong}
  let enface=("MS PMincho",)+latin-serif
  let labels(a)=units(a).map(u=>str(orgs.position(o=>o.name==u.name)+1)).join(",*")
  let authorline(en:false)={
    let aa=if en{authors.filter(a=>has(a.at("name_en",default:"")))}else{authors}
    aa.map(a=>[#if en{a.name_en}else{a.name}#if has(labels(a)){super("*"+labels(a))}]).join([　])
  }
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:30mm),numbering:none,columns:2)
  set columns(gutter:8.8mm)
  set text(font:face,size:10pt,lang:if english{"en"}else{"ja"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:1em,justify:true,leading:3.7pt,spacing:3.7pt)
  set heading(numbering:"1.1.")
  show heading:set text(font:headface,size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:10.5pt)
  show heading:set block(above:8pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  set figure(gap:4pt)
  set figure.caption(separator:[　])
  show figure:set block(above:5pt,below:5pt)
  show figure.caption:set text(font:headface,size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]})
  show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[図]})
  show table:set text(font:face,size:10pt)
  set table(inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  let ab=if english and has(s("abstract-en")){s("abstract-en")}else{s("abstract")}
  place(top,scope:"parent",float:true,{
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    v(5mm)
    align(center,{
      text(font:headface,size:16pt,weight:"bold",meta.title)
      if not english and has(g("title_en")){parbreak();text(font:enface,size:11pt,g("title_en"))}
      if authors.len()>0{
        v(7pt)
        text(size:if english{10pt}else{12pt},authorline())
      }
      if not english and authors.any(a=>has(a.at("name_en",default:""))){
        parbreak()
        text(font:enface,size:10pt,authorline(en:true))
      }
      if orgs.len()>0{
        parbreak()
        text(size:if english{10pt}else{12pt},orgs.enumerate().map(((j,u))=>[#u.name#super("*"+str(j+1))]).join([　]))
      }
      if not english{
        for (j,u) in orgs.enumerate(){
          if has(u.at("name_en",default:"")){parbreak();text(font:enface,size:10pt,[#u.name_en#super("*"+str(j+1))])}
        }
      }
    })
    if has(ab){
      v(6pt)
      set par(first-line-indent:0pt,justify:true,leading:3.7pt,spacing:3.7pt)
      if english{[*Abstract* ]}else{[*＜あらまし＞*　]}
      ab
      parbreak()
    }
    let key=if english{if meta.keywords_en_list.len()>0{meta.keywords_en_list}else{meta.keywords_list}}else{meta.keywords_list}
    if key.len()>0{
      v(4pt)
      if english{[*Keywords* #key.join(", ")]}else{[*＜キーワード＞*　#key.join("，")]}
      parbreak()
    }
    v(8pt)
  })
  slots.body
  if named and has(s("acknowledgements")){heading(numbering:none,if english{[Acknowledgments]}else{[謝辞]});s("acknowledgements")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,if english{[References]}else{[参考文献]})
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:3.7pt,entry-spacing:3.7pt)}
    else if has(s("bib_manual")){render-bib(s("bib_manual"),size:10pt,leading:3.7pt,entry-spacing:3.7pt)}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:if english{[Appendix]}else{[付録]})
    s("appendix")
  }
  if not english and has(s("abstract-en")) {
    block(width:100%,text(style:"italic",if meta.at("lang_code",default:"ja")=="ja" {"英文要旨欄は英語原稿用です。原稿の言語を「English」に切り替えて出力してください。"} else if meta.at("lang",default:"ja-JP")=="zh-TW" {"英文摘要欄用於英文稿件，請切換論文語言為「英文」後匯出。"} else if meta.at("lang_code",default:"ja")=="zh" {"英文摘要栏用于英文稿件，请切换论文语言为“英文”后导出。"} else {"The English abstract field is used in English papers. Select “English” to export it."}))
  }
}

